# Protocol

Status: **draft v1 (P0)**. Implemented so far: the message envelope and version check in
`packages/setu_protocol`. Everything else is planned and gets finalized in the phase named next to it.
The server mirrors the Dart schemas with zod; this file is the human-readable contract.

## 1. Envelope (implemented)

Every JSON message is one object:

```json
{ "v": 1, "t": "hello", "name": "Rahim's PC" }
```

| Key | Type | Rule |
|---|---|---|
| `v` | integer ≥ 1 | protocol version of the sender |
| `t` | string | message type, `snake_case`, 1–64 chars of `a-z`, `0-9`, `_` |
| other keys | any JSON | fields of that message type; `v` and `t` are reserved |

Dart: `Envelope` in `package:setu_protocol`. Current version: `kProtocolVersion = 1`, oldest
accepted: `kMinSupportedProtocolVersion = 1`.

## 2. Versioning

- A receiver accepts `kMinSupportedProtocolVersion ≤ v ≤ kProtocolVersion`.
- If the server receives an unsupported `v`, it answers `{"v":1,"t":"update_required","min":N}` and
  closes the socket. Peers do the same over `ctrl`.
- Adding an optional field does not bump `v`. Removing or changing a field does.

## 3. Transports

| Transport | Address | Phase |
|---|---|---|
| LAN signaling | `ws://<host-ip>:47801/` (WebSocket served by the host app) | P2 |
| Internet signaling | `wss://SERVER_DOMAIN/ws` | P6 |
| Server health | `GET /health` → `200 {"status":"ok"}` | P0 (implemented) |
| Peer data | WebRTC data channels `ctrl`, `input`, `motion`, `file` (see ARCHITECTURE.md) | P2+ |

## 4. LAN discovery (finalize in P1)

- **mDNS / DNS-SD** through `bonsoir`: service type `_setu._tcp`, port = LAN signaling port (47801).
  Draft TXT keys: `v` (protocol version), `id` (device fingerprint, short), `n` (device name),
  `p` (platform: `windows`, `android`, …).
- **UDP multicast fallback** (LocalSend-style idea, our own implementation): announce to group
  `239.255.47.80`, UDP port `47802`, TTL 1; peers reply by unicast. Draft payload = the envelope
  `{"v":1,"t":"announce", ...same fields as the TXT record}`.
- **Manual IP**: the controller connects to `ws://<ip>:47801/` directly.

## 5. Ports

| Port | Protocol | Use |
|---|---|---|
| 47801 | TCP | LAN signaling WebSocket (host app) |
| 47802 | UDP | LAN multicast discovery (draft) |
| 5353 | UDP | mDNS |
| 8080 | TCP | signaling server inside Docker (behind Caddy TLS on 443) |
| 3478 / 5349 | UDP+TCP / TLS | TURN (P6) |

## 6. Message catalogue (planned)

| `t` | Direction | Phase |
|---|---|---|
| `update_required` | server/peer → client | P2/P6 |
| `announce` | multicast | P1 |
| `hello`, `accept`, `reject` | controller ↔ host (LAN) | P2 |
| `sdp`, `ice` | both ways, relayed | P2/P6 |
| `register`, `challenge`, `registered` | client ↔ server | P6 |
| `connect_request`, `presence` | via server | P6 |
| `turn_credentials` | server → client | P6 |
| `auth_*` (OPAQUE messages) | over `ctrl` | P5 |
| `perm`, `monitors`, `clipboard`, `chat`, `file_offer`, `resume` | over `ctrl` | P4–P10 |

## 7. Binary layouts (planned)

- `input` and `motion` channel frames: P2/P4.
- `file` channel frames (transferId, chunkIndex, flags, payload): P9.

## 8. Limits (planned)

Server message size limit, per-IP and per-device rate limits: P6. File chunks: 64 KiB (16 KiB fallback).
