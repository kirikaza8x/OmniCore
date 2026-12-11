# 0010: gateway serves the web client at /

- Status: implemented, unbuilt (nginx config not run; CI `nginx -t` check decides)
- Date: 2026-12-11
- Owner: Claude session with the repo owner
- Related: [0009](0009-angular-client.md), [ADR 0005](../decisions/0005-web-client.md), [ADR 0013](../decisions/0013-angular-web-client.md)

## Problem
The web client is its own container on :3000 (profile `web`). The gateway on :8080 never proxied it and answered `/` with a redirect to Swagger,
so the front end and the API had two origins. The owner wants the front end served at `/` through the gateway.

## Change
- `infra/docker/nginx/nginx.conf`: new catch-all `location /` proxying to `web:3000` (lazy DNS like the services, so the gateway still starts without `web`); the old `/` redirect is removed; if `web` is not running, 502/503/504 fall back to a redirect to `/swagger/`.
- New `location /api/v1/` guard returns a JSON 404, so an unknown API path never reaches the web catch-all and comes back as an HTML page. The specific `/api/v1/auth/`, `/users/`, `/notifications/` blocks still win (longer prefix).
- Unchanged: Swagger, specs, jwks, rate limits, the published port 3000 of `web`, and `API_BASE_URL: http://gateway:80` (the web server calls the gateway; it does not loop back to itself).
- The web client's own routes `/api/auth/*` and `/api/proxy/*` do not collide with `/api/v1/*` and go through the catch-all.

## Not done / open
- No WebSocket upgrade headers (production build). A dev server behind the gateway would need them.
- Rate limits are keyed on the address nginx sees, and the web server calls the gateway from one container address, so web users share one login-rate bucket (existing behaviour, not changed here; see S2/S3 in repo-check).
- The Angular client has no compose service yet; when it does, it takes over `/` (plan 0009 step 5).
- Cookies: `COOKIE_SECURE` stays false for plain HTTP; with HTTPS in front, set it true.

## Test
CI infra-config job (nginx -t in the pinned image). By hand: `docker compose --profile web up -d --build web`, open http://localhost:8080/ (login page), http://localhost:8080/swagger/ (Swagger), `curl -i localhost:8080/api/v1/nope` (JSON 404). Stop `web` and reload `/`: it should redirect to Swagger.
