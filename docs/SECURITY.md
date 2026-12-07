# Security

Status: **draft (P0)**. The full threat model is written and verified in P5. Nothing below is
implemented yet unless marked.

## Principles

- Deny by default. The host always sees who is connected and can disconnect in one tap.
- No hand-rolled crypto: only vetted Rust crates through `setu_core`.
- Secrets never go into git, chat, logs or source code (`.env` is gitignored; `.env.example` only).
- Servers only introduce devices. They never see media, files, clipboard data or passwords.
- No telemetry by default; logs stay on the device.

## Assets

Screen contents, input control of the host, files, clipboard, microphone audio, device private keys,
permanent passwords (stored only as OPAQUE registration records), trusted-device list, session log.

## Adversaries (to be expanded in P5)

| Adversary | Example | Main defence |
|---|---|---|
| Network attacker on LAN/Internet | sniff or modify traffic | DTLS-SRTP, WSS, channel binding |
| Compromised signaling server | MITM by swapping SDP fingerprints | OPAQUE context includes both DTLS fingerprints and device keys |
| Scammer | social-engineers a user into accepting | attended mode default, anti-scam warnings, visible host banner |
| Malicious controller | brute-forces passwords or IDs | OPAQUE (no offline dictionary attack), backoff after 5 failures, rate limits, uniform errors |
| Malicious file sender | path traversal, huge files | path sanitizer, receiver must accept, size limits |
| Local malware | reads secrets on disk | keys in OS keystore (DPAPI / Android Keystore), strict-ACL named pipe |

## Identity (P1)

Ed25519 key pair generated on first run; private key in the OS keystore; fingerprint = hash of the
public key.

## Authentication (P5)

- After DTLS is up, run OPAQUE (`opaque-ke`, RFC 9807) over `ctrl`.
- Context = sorted DTLS fingerprints + both device public keys + session id, so a MITM (including a
  compromised signaling server) makes the handshake fail.
- One-time codes: the host creates a fresh registration record locally for each session.
- Trusted devices sign the same context with their pinned Ed25519 key.
- After 5 failures: exponential backoff, notify the host, log the attempt.

## Transport

- WebRTC DTLS-SRTP for media and data channels; TURN relays only encrypted packets.
- Signaling over WSS only (Internet); LAN signaling is plain WebSocket but carries no secrets and is
  bound by the OPAQUE context.
- TURN credentials: time-limited HMAC (`use-auth-secret`), at most 24 hours, issued per session.

## Server hardening (P6)

WSS only, zod validation, message size limits, per-IP and per-device rate limits, uniform errors
against ID enumeration, Firestore rules deny all client access (implemented: `server/firebase/firestore.rules`).

## Crypto choices (planned crates, versions verified 2026-12-08)

| Need | Crate | Version |
|---|---|---|
| PAKE | `opaque-ke` | 4.0.1 |
| Signatures | `ed25519-dalek` | 3.0.0 |
| Password hashing inside OPAQUE | `argon2` | 0.6.0 |
| Hashing | `sha2` | 0.11.3 |
| Secret wiping | `zeroize` | 1.9.2 |
