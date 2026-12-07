# Setu signaling server

Introduces devices to each other (registration, IDs, presence, SDP/ICE relay, TURN credentials).
It never carries media, files, clipboard data or passwords. P0 implements only `GET /health`.

Stack: Node.js 26 LTS (runs TypeScript directly through type stripping), Fastify 5, zod 4, vitest.
See docs/DECISIONS.md (ADR-0006) for why.

## Run locally (Windows, from the repo root)

```powershell
. .\tools\dev-env.ps1          # Node 26 first on PATH
cd server\signaling
npm ci
npm test                       # vitest
npm run typecheck              # tsc --noEmit
npm start                      # http://localhost:8080/health
```

Configuration: environment variables `SETU_HOST`, `SETU_PORT`, `SETU_LOG_LEVEL` (see `.env.example`).

## Docker

```powershell
docker build -t setu-signaling .
docker run --rm -p 8080:8080 setu-signaling
```

Full deployment (signaling + coturn + Caddy) arrives in P6 under `server/deploy/`.
