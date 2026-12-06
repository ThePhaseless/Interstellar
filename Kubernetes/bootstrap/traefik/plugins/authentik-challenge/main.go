// Package authentikchallenge sits in front of the Authentik forwardAuth middleware.
// The outpost answers every unauthenticated request with a redirect to its login
// page. Clients that are not browsers (WebDAV, curl, API clients) cannot follow it;
// they send credentials only after a 401 challenge. This middleware rewrites that
// one redirect into the challenge and leaves every other response alone.
package authentikchallenge

import (
	"bufio"
	"context"
	"fmt"
	"net"
	"net/http"
	"net/url"
	"strings"
)

// Config is the plugin configuration.
type Config struct {
	Realm string `json:"realm,omitempty"`
}

// CreateConfig returns the default configuration.
func CreateConfig() *Config {
	return &Config{Realm: "authentik"}
}

type challenge struct {
	next  http.Handler
	realm string
}

// New creates the middleware.
func New(_ context.Context, next http.Handler, config *Config, _ string) (http.Handler, error) {
	return &challenge{next: next, realm: config.Realm}, nil
}

func (c *challenge) ServeHTTP(rw http.ResponseWriter, req *http.Request) {
	if isBrowser(req) {
		// Browsers keep the original writer, so their traffic never crosses interpreted code.
		c.next.ServeHTTP(rw, req)
		return
	}
	c.next.ServeHTTP(&writer{ResponseWriter: rw, realm: c.realm}, req)
}

// isBrowser reports whether a browser sent the request. Current browsers send
// Sec-Fetch-Mode on every HTTPS request; older ones still ask for text/html when
// they navigate. Another client that asks for text/html (older Java) keeps the
// redirect it gets today.
func isBrowser(req *http.Request) bool {
	return req.Header.Get("Sec-Fetch-Mode") != "" ||
		strings.Contains(req.Header.Get("Accept"), "text/html")
}

// isAuthentikLogin reports whether location is the outpost's OAuth authorize
// redirect: its redirect_uri always ends in the outpost callback path.
func isAuthentikLogin(location string) bool {
	u, err := url.Parse(location)
	if err != nil {
		return false
	}
	callback, err := url.Parse(u.Query().Get("redirect_uri"))
	return err == nil && strings.HasSuffix(callback.Path, "/outpost.goauthentik.io/callback")
}

type writer struct {
	http.ResponseWriter
	realm      string
	challenged bool
}

func (w *writer) WriteHeader(code int) {
	h := w.Header()
	if code >= 300 && code < 400 && isAuthentikLogin(h.Get("Location")) {
		h.Del("Location")
		h.Del("Set-Cookie") // the pre-login session cookie is useless to these clients
		h.Del("Content-Length")
		h.Del("Content-Type")
		h.Set("WWW-Authenticate", `Basic realm="`+w.realm+`"`)
		w.challenged = true
		code = http.StatusUnauthorized
	}
	w.ResponseWriter.WriteHeader(code)
}

func (w *writer) Write(p []byte) (int, error) {
	if w.challenged {
		return len(p), nil // drop the redirect's HTML body
	}
	n, err := w.ResponseWriter.Write(p)
	// Yaegi hides this type's extra methods from Traefik, except Hijack. Traefik
	// can therefore not flush through it, so flush here to keep streams moving.
	if f, ok := w.ResponseWriter.(http.Flusher); ok {
		f.Flush()
	}
	return n, err
}

// Hijack keeps WebSocket upgrades working.
func (w *writer) Hijack() (net.Conn, *bufio.ReadWriter, error) {
	h, ok := w.ResponseWriter.(http.Hijacker)
	if !ok {
		return nil, nil, fmt.Errorf("%T is not an http.Hijacker", w.ResponseWriter)
	}
	return h.Hijack()
}
