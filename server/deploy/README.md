# Deploy (P6)

Planned: one-command deploy on a small VPS with Docker Compose.

- `docker-compose.yml`: signaling (`server/signaling/Dockerfile`) + coturn + Caddy (automatic TLS).
- `turnserver.conf`: coturn with `use-auth-secret` (time-limited HMAC credentials issued by the server).
- `Caddyfile`: TLS for `SERVER_DOMAIN` (placeholder `setu.example.com`), reverse proxy `/ws` and `/health`.

Secrets (TURN shared secret, Firebase service account) come from a gitignored `.env`; only
`.env.example` is committed. Users can self-host with the same files.
