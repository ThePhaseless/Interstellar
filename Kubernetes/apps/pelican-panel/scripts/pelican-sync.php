<?php

// One pelican-sync pass, run every SYNC_INTERVAL by the pelican-sync sidecar
// (../deployment.yaml). It ensures the pelican-k8s node, copies its token into the
// Secret pelican-gateway-token, and makes Root Admin match Authentik's admins group.
// Allocations and eggs stay manual. `php pelican-sync.php --self-test` checks the
// pure logic without booting Laravel.

const NODE_NAME = 'pelican-k8s';
const NODE_FQDN = 'games.nerine.dev';
// Reset every pass: they mirror git (the games.nerine.dev IngressRoute, TLS at Traefik
// on 443), and a UI edit to any of them breaks every panel-to-gateway call.
const NODE_ENFORCED = ['fqdn' => NODE_FQDN, 'scheme' => 'https', 'behind_proxy' => true, 'daemon_connect' => 443];
// Used only when the node is created, so Admin > Nodes edits stick. Memory, disk and CPU
// are 0, which Pelican treats as unlimited (Node::isViable checks only limits above 0):
// one node, trusted users, no quota.
const NODE_CREATE = [
    '--name' => NODE_NAME,
    '--description' => 'pelican-k8s gateway (created by pelican-sync)',
    '--fqdn' => NODE_FQDN,
    '--public' => '1',
    '--scheme' => 'https',
    '--proxy' => '1',
    '--maintenance' => '0',
    '--maxMemory' => '0',
    '--overallocateMemory' => '0',
    '--maxDisk' => '0',
    '--overallocateDisk' => '0',
    '--maxCpu' => '0',
    '--overallocateCpu' => '0',
    '--uploadSize' => '256',
    '--daemonListeningPort' => '8080',
    '--daemonConnectingPort' => '443',
    '--daemonSFTPPort' => '2022',
    '--daemonSFTPAlias' => '',
    '--daemonBase' => '/var/lib/pelican/volumes',
    '--no-interaction' => true,
];

const NS = 'pelican';
const SECRET = 'pelican-gateway-token';
const K8S = 'https://kubernetes.default.svc';
const SA_DIR = '/var/run/secrets/kubernetes.io/serviceaccount';
const AK_URL = 'https://auth.nerine.dev/api/v3/core/groups/?name=admins&include_users=true';
const AK_TOKEN_FILE = '/var/run/secrets/authentik/token';
const STATE_DIR = '/tmp';

function say(string $m): void
{
    fwrite(STDOUT, "pelican-sync: $m\n");
}

// Curl errors carry the elapsed time ("after 10001 milliseconds", "after 3071 ms"), which
// changes every pass, so it is dropped from the key that decides whether to log again.
function dedupKey(string $err): string
{
    return preg_replace('/\d+ (ms|milliseconds)\b/', 'N $1', $err);
}

// Prints a section's error only when it first appears or changes, and "recovered" when it
// clears, so a dependency that stays down logs one line instead of one per pass.
function report(string $section, ?string $err): void
{
    $file = STATE_DIR . "/pelican-sync.$section.err";
    $last = is_file($file) ? (string) file_get_contents($file) : null;
    if ($err === null) {
        if ($last !== null) {
            unlink($file);
            say("$section: recovered");
        }

        return;
    }
    $key = dedupKey($err);
    if ($key !== $last) {
        file_put_contents($file, $key);
        say("$section: $err");
    }
}

// Messages come from status codes and API error bodies only, never from request headers,
// so no token can reach the log.
function section(string $name, callable $fn): mixed
{
    try {
        $result = $fn();
        report($name, null);

        return $result;
    } catch (Throwable $e) {
        $msg = preg_replace('/\s+/', ' ', trim($e->getMessage()));
        report($name, substr((new ReflectionClass($e))->getShortName() . ': ' . $msg, 0, 500));

        return null;
    }
}

/**
 * Authentik uids of active members of the admins group, from the Authentik groups API.
 * The uid is the OIDC sub this provider sends (default sub_mode), which Pelican stores
 * in users.oauth.authentik; panel email is not used because users can edit it.
 */
function adminUids(array $body): array
{
    $results = $body['results'] ?? null;
    if (!is_array($results) || !array_is_list($results) || count($results) !== 1) {
        throw new RuntimeException('expected exactly one group named admins; changing nothing');
    }
    if (($results[0]['name'] ?? null) !== 'admins') {
        throw new RuntimeException('the group returned is not admins; changing nothing');
    }
    if (!is_array($results[0]['users_obj'] ?? null)) {
        throw new RuntimeException('users_obj missing from the admins group; changing nothing');
    }
    $uids = [];
    foreach ($results[0]['users_obj'] as $u) {
        $uid = is_string($u['uid'] ?? null) ? trim($u['uid']) : '';
        if (($u['is_active'] ?? null) === true && $uid !== '') {
            $uids[] = $uid;
        }
    }
    if ($uids === []) {
        throw new RuntimeException('admins has no active member with a uid; changing nothing');
    }

    return array_values(array_unique($uids));
}

/**
 * @param  list<array{id:int, username:string, sub:string, root:bool}>  $users  sub is users.oauth.authentik
 * @return array{grant:list<array>, revoke:list<array>, held:bool}
 */
function planAdmins(array $uids, array $users): array
{
    $grant = $revoke = [];
    $roots = 0;
    foreach ($users as $u) {
        $member = $u['sub'] !== '' && in_array($u['sub'], $uids, true);
        $roots += $u['root'] ? 1 : 0;
        if ($member && !$u['root']) {
            $grant[] = $u;
        } elseif (!$member && $u['root']) {
            $revoke[] = $u;
        }
    }
    // Never revoke down to zero Root Admins, e.g. while no admins member has a panel account yet.
    $held = $revoke !== [] && $roots - count($revoke) + count($grant) === 0;

    return ['grant' => $grant, 'revoke' => $held ? [] : $revoke, 'held' => $held];
}

function ensureNode(): App\Models\Node
{
    $nodes = App\Models\Node::query()->where('name', NODE_NAME)->orWhere('fqdn', NODE_FQDN)->get();
    if ($nodes->count() > 1) {
        throw new RuntimeException($nodes->count() . ' nodes match name ' . NODE_NAME . ' or fqdn ' . NODE_FQDN . '; leaving them alone');
    }
    if ($nodes->isEmpty()) {
        if (Illuminate\Support\Facades\Artisan::call('p:node:make', NODE_CREATE) !== 0) {
            throw new RuntimeException('p:node:make failed: ' . trim(Illuminate\Support\Facades\Artisan::output()));
        }
        $node = App\Models\Node::query()->where('name', NODE_NAME)->sole();
        say("node " . NODE_NAME . ": created (id $node->id)");

        return $node;
    }
    $node = $nodes->first();
    $node->fill(NODE_ENFORCED);
    if ($node->isDirty()) {
        $fields = implode(', ', array_keys($node->getDirty()));
        $node->save();
        say("node $node->name: reset $fields to the values in git");
    }

    return $node;
}

function syncSecret(App\Models\Node $node): void
{
    $token = trim((string) @file_get_contents(SA_DIR . '/token'));
    if ($token === '') {
        throw new RuntimeException('no ServiceAccount token mounted');
    }
    $client = fn () => Illuminate\Support\Facades\Http::withToken($token)
        ->withOptions(['verify' => SA_DIR . '/ca.crt'])->acceptJson()->timeout(10);
    $url = K8S . '/api/v1/namespaces/' . NS . '/secrets/' . SECRET;

    // A 404 is reported, never fixed: the Secret is ArgoCD's to create.
    $live = $client()->get($url)->throw()->json('data') ?? [];
    $want = ['token_id' => base64_encode($node->daemon_token_id), 'token' => base64_encode($node->daemon_token)];
    $changed = array_keys(array_filter($want, fn ($v, $k) => ($live[$k] ?? null) !== $v, ARRAY_FILTER_USE_BOTH));
    if ($changed === []) {
        return;
    }
    $client()->withBody(json_encode(['data' => $want]), 'application/merge-patch+json')->patch($url)->throw();
    say('secret ' . SECRET . ': updated ' . implode(', ', $changed));
}

function syncAdmins(): void
{
    // Locks profile edits of email and username. Linking by email is off, so a user who took
    // someone's email would block that person's first sign-in; the lock leaves only the first
    // pass after an account is created for that.
    $locked = App\Models\User::query()->where('is_managed_externally', false)->update(['is_managed_externally' => true]);
    if ($locked > 0) {
        say("users: marked $locked managed externally");
    }

    $token = trim((string) @file_get_contents(AK_TOKEN_FILE));
    if ($token === '') {
        throw new RuntimeException('no Authentik token mounted yet (Terraform Apps CI creates it)');
    }
    $body = Illuminate\Support\Facades\Http::withToken($token)->acceptJson()->timeout(15)->get(AK_URL)->throw()->json();
    $uids = adminUids(is_array($body) ? $body : []);

    $root = App\Models\Role::getRootAdmin();
    $users = App\Models\User::query()->with('roles')->get()->map(fn ($u) => [
        'id' => $u->id, 'username' => $u->username, 'sub' => (string) ($u->oauth['authentik'] ?? ''), 'root' => $u->isRootAdmin(),
    ])->all();
    $plan = planAdmins($uids, $users);

    foreach ($plan['grant'] as $u) {
        App\Models\User::query()->findOrFail($u['id'])->assignRole($root);
        say("admins: granted Root Admin to {$u['username']} (id {$u['id']})");
    }
    foreach ($plan['revoke'] as $u) {
        App\Models\User::query()->findOrFail($u['id'])->removeRole($root);
        say("admins: revoked Root Admin from {$u['username']} (id {$u['id']})");
    }
    if ($plan['held']) {
        throw new RuntimeException('not revoking: it would leave the panel without a Root Admin');
    }
}

// Not assert(): the image's php.ini sets zend.assertions=-1, which compiles asserts out.
function check(bool $ok, string $what): void
{
    if (!$ok) {
        throw new RuntimeException("self-test failed: $what");
    }
}

function throws(callable $fn): bool
{
    try {
        $fn();
    } catch (RuntimeException) {
        return true;
    }

    return false;
}

function selfTest(): void
{
    $group = fn (array $users, string $name = 'admins') => ['results' => [['name' => $name, 'users_obj' => $users]]];
    $user = fn (int $id, string $sub, bool $root) => ['id' => $id, 'username' => "u$id", 'sub' => $sub, 'root' => $root];
    $ids = fn (array $list) => array_column($list, 'id');

    check(throws(fn () => adminUids([])), 'adminUids throws on an empty body');
    check(throws(fn () => adminUids(['results' => []])), 'adminUids throws on no results');
    check(throws(fn () => adminUids(['results' => [['name' => 'admins', 'users_obj' => []], ['name' => 'admins', 'users_obj' => []]]])), 'adminUids throws on two results');
    check(throws(fn () => adminUids($group([['uid' => 'a', 'is_active' => true]], 'vips'))), 'adminUids throws on a group not named admins');
    check(throws(fn () => adminUids(['results' => [['name' => 'admins']]])), 'adminUids throws on missing users_obj');
    check(throws(fn () => adminUids($group([['uid' => 'a', 'is_active' => false], ['uid' => ' ', 'is_active' => true], ['email' => 'a@x.com', 'is_active' => true]]))), 'adminUids throws when no active member has a uid');
    check(adminUids($group([['uid' => 'a', 'email' => 'a@x.com', 'is_active' => true], ['uid' => 'b', 'is_active' => false], ['uid' => 'a', 'is_active' => true]])) === ['a'], 'adminUids keeps unique active uids');

    $p = planAdmins(['a'], [$user(1, 'a', false)]);
    check($ids($p['grant']) === [1] && $p['revoke'] === [] && !$p['held'], 'planAdmins grants a member by Authentik uid');
    $p = planAdmins(['a'], [$user(1, 'a', true), $user(2, 'c', true)]);
    check($p['grant'] === [] && $ids($p['revoke']) === [2] && !$p['held'], 'planAdmins revokes a non-member');
    $p = planAdmins(['a'], [$user(2, 'c', true)]);
    check($p['revoke'] === [] && $p['held'], 'planAdmins never revokes the last Root Admin');
    $p = planAdmins(['a'], [$user(2, 'c', true), $user(1, 'a', false)]);
    check($ids($p['grant']) === [1] && $ids($p['revoke']) === [2] && !$p['held'], 'planAdmins swaps the Root Admin when the grant lands in the same pass');
    $p = planAdmins(['a'], [$user(3, '', false)]);
    check($p['grant'] === [] && $p['revoke'] === [], 'planAdmins never matches a user with no Authentik link');
    // The admin's email on a different Authentik identity (an edited profile) must not count.
    $p = planAdmins(['owner-uid'], [['id' => 5, 'username' => 'gamer', 'email' => 'owner@x.com', 'sub' => 'gamer-uid', 'root' => false]]);
    check($p['grant'] === [], 'planAdmins ignores a matching email on another Authentik identity');

    check(dedupKey('cURL error 28: timed out after 10001 milliseconds') === dedupKey('cURL error 28: timed out after 10007 milliseconds'), 'dedupKey ignores the elapsed time of a timeout');
    check(dedupKey('cURL error 7: Failed to connect to x port 443 after 3074 ms: refused') === dedupKey('cURL error 7: Failed to connect to x port 443 after 3071 ms: refused'), 'dedupKey ignores the elapsed time of a connect failure');
    check(dedupKey('HTTP 500') !== dedupKey('HTTP 502'), 'dedupKey keeps other numbers');

    say('self-test ok');
}

if (in_array('--self-test', $argv, true)) {
    selfTest();
    exit(0);
}

// A boot failure (bad .env, broken plugin) is reported like a section, so the loop logs it once.
$booted = section('boot', function () {
    chdir('/var/www/html');
    require 'vendor/autoload.php';
    $app = require 'bootstrap/app.php';
    $app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

    return true;
});
if ($booted === null) {
    exit(0);
}

$node = section('node', 'ensureNode');
if ($node !== null) {
    section('secret', fn () => syncSecret($node));
}
section('admins', 'syncAdmins');
exit(0);
