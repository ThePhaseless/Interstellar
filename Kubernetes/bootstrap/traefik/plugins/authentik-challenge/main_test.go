package authentikchallenge

import (
	"context"
	"net/http"
	"net/http/httptest"
	"testing"
)

const loginRedirect = "https://auth.example.com/application/o/authorize/?client_id=abc" +
	"&redirect_uri=https%3A%2F%2Ffiles.example.com%2Foutpost.goauthentik.io%2Fcallback%3FX-authentik-auth-callback%3Dtrue" +
	"&response_type=code&state=xyz"

// redirectTo stands in for forwardAuth relaying the outpost's answer, or for an app.
func redirectTo(location string) http.Handler {
	return http.HandlerFunc(func(rw http.ResponseWriter, _ *http.Request) {
		rw.Header().Set("Location", location)
		rw.Header().Add("Set-Cookie", "authentik_proxy_abc=state; Path=/")
		rw.Header().Set("Content-Type", "text/html; charset=utf-8")
		rw.WriteHeader(http.StatusFound)
		_, _ = rw.Write([]byte(`<a href="/login">Found</a>.`))
	})
}

func serve(t *testing.T, next http.Handler, method string, header http.Header) *httptest.ResponseRecorder {
	t.Helper()
	handler, err := New(context.Background(), next, CreateConfig(), "authentik-challenge")
	if err != nil {
		t.Fatal(err)
	}
	req := httptest.NewRequest(method, "https://files.example.com/members/", nil)
	for k, v := range header {
		req.Header[k] = v
	}
	rec := httptest.NewRecorder()
	handler.ServeHTTP(rec, req)
	return rec
}

func TestLoginRedirectBecomesChallengeForNonBrowsers(t *testing.T) {
	for _, method := range []string{"PROPFIND", "OPTIONS", http.MethodGet, http.MethodPut} {
		rec := serve(t, redirectTo(loginRedirect), method, http.Header{"Authorization": {"Basic bad"}})
		if rec.Code != http.StatusUnauthorized {
			t.Errorf("%s: status = %d, want 401", method, rec.Code)
		}
		if got := rec.Header().Get("WWW-Authenticate"); got != `Basic realm="authentik"` {
			t.Errorf("%s: WWW-Authenticate = %q", method, got)
		}
		for _, name := range []string{"Location", "Set-Cookie"} {
			if got := rec.Header().Get(name); got != "" {
				t.Errorf("%s: %s = %q, want none", method, name, got)
			}
		}
		if rec.Body.Len() != 0 {
			t.Errorf("%s: body = %q, want empty", method, rec.Body)
		}
	}
}

func TestBrowsersKeepLoginRedirect(t *testing.T) {
	for name, header := range map[string]http.Header{
		"current browser": {"Sec-Fetch-Mode": {"navigate"}},
		"fetch from page": {"Sec-Fetch-Mode": {"cors"}, "Accept": {"*/*"}},
		"old browser":     {"Accept": {"text/html,application/xhtml+xml,*/*;q=0.8"}},
	} {
		rec := serve(t, redirectTo(loginRedirect), http.MethodGet, header)
		if rec.Code != http.StatusFound || rec.Header().Get("Location") != loginRedirect {
			t.Errorf("%s: got %d %q, want the login redirect", name, rec.Code, rec.Header().Get("Location"))
		}
		if rec.Header().Get("WWW-Authenticate") != "" || rec.Header().Get("Set-Cookie") == "" {
			t.Errorf("%s: response was altered: %v", name, rec.Header())
		}
	}
}

func TestOtherResponsesPassUntouched(t *testing.T) {
	for name, next := range map[string]http.Handler{
		"app redirect":     redirectTo("https://files.example.com/members/?login"),
		"other OAuth":      redirectTo("https://auth.example.com/application/o/authorize/?redirect_uri=https%3A%2F%2Fapp.example.com%2Fcallback"),
		"outpost sign-out": redirectTo("/outpost.goauthentik.io/sign_out"),
	} {
		rec := serve(t, next, "PROPFIND", nil)
		if rec.Code != http.StatusFound || rec.Header().Get("WWW-Authenticate") != "" || rec.Body.Len() == 0 {
			t.Errorf("%s: got %d %v, want the redirect unchanged", name, rec.Code, rec.Header())
		}
	}

	multiStatus := http.HandlerFunc(func(rw http.ResponseWriter, _ *http.Request) {
		rw.WriteHeader(http.StatusMultiStatus)
		_, _ = rw.Write([]byte("<multistatus/>"))
	})
	rec := serve(t, multiStatus, "PROPFIND", nil)
	if rec.Code != http.StatusMultiStatus || rec.Body.String() != "<multistatus/>" {
		t.Errorf("allowlisted or authenticated request: got %d %q", rec.Code, rec.Body)
	}
	if !rec.Flushed {
		t.Error("allowlisted or authenticated request: write was not flushed, streams would stall")
	}
}
