# Architecture

Status: **draft (P0)**. Sections marked *(planned)* describe the target design from MASTER_PROMPT §4
and are not implemented yet.

## Components

| Component | Path | Tech | Status |
|---|---|---|---|
| Client app (host + controller) | `apps/client` | Flutter, Riverpod, go_router, ARB l10n (en, bn) | P0 skeleton |
| Protocol | `packages/setu_protocol` | pure Dart: envelope `{v, t}`, codecs, versioning | P0 skeleton |
| Platform interface | `packages/setu_platform_interface` | pure Dart: interfaces + capability flags | P0 skeleton |
| Windows platform code | `packages/setu_windows` | federated plugin, C++/Win32, Pigeon | *(planned, P0 step)* |
| Android platform code | `packages/setu_android` | federated plugin, Kotlin, Pigeon | *(planned, P0 step)* |
| Crypto core | `native/rust/setu_core` | Rust via flutter_rust_bridge 2.x: OPAQUE, Ed25519, Argon2id | *(planned, P0 step)* |
| Windows service | `native/rust/setu_service_win` | Rust `windows-service`, LocalSystem | *(planned, P12)* |
| Signaling server | `server/signaling` | Node.js 26, TypeScript, Fastify, zod | P0: `/health` only |
| Relay | `server/deploy` | coturn (`use-auth-secret`) | *(planned, P6)* |
| Accounts | `server/firebase` | Firebase Auth; Firestore via Admin SDK only | *(planned, P7)* |

```mermaid
flowchart LR
  subgraph Client["apps/client (Flutter)"]
    UI[features/*] --> Proto[setu_protocol]
    UI --> PI[setu_platform_interface]
    UI --> Core[setu_core via FRB]
    UI --> RTC[flutter_webrtc]
  end
  PI -. implemented by .-> Win[setu_windows]
  PI -. implemented by .-> And[setu_android]
  Client <-- "WSS: SDP/ICE, presence" --> Sig[signaling server]
  Client <-- "DTLS-SRTP + data channels (P2P)" --> Peer[peer device]
  Client <-. "encrypted relay only" .-> TURN[coturn]
  Sig --> FS[(Firestore, server-only)]
```

## Layering rules

1. `features/*` code depends only on `setu_protocol`, `setu_platform_interface`, `setu_core` and
   pure-Dart packages. It never imports `setu_windows` or `setu_android`.
2. Platform implementations register themselves (`dartPluginClass`) and report capability flags.
   The UI hides features whose flag is false.
3. A new OS = a new `setu_<os>` package; shared code stays untouched.

## Roles *(planned)*

Every app can be a **host** (shares its screen) and a **controller** (views and controls). Version 1
allows one hosted session at a time.

## Connection paths *(planned)*

### LAN (works offline)

```mermaid
sequenceDiagram
  participant C as Controller
  participant H as Host
  H-->>C: mDNS _setu._tcp / UDP multicast announce
  C->>H: WebSocket ws://host:47801 (local signaling)
  H->>H: Accept dialog (attended mode)
  C->>H: SDP offer / ICE (host candidates)
  H->>C: SDP answer / ICE
  C<<->>H: DTLS up → OPAQUE over ctrl → media + data channels
```

### Internet (by Setu ID or alias)

```mermaid
sequenceDiagram
  participant C as Controller
  participant S as Signaling (WSS)
  participant H as Host
  C->>S: connect_request(setuId)
  S->>H: connect_request (relayed)
  H->>S: accept (after host decision)
  C->>S: SDP/ICE (relayed both ways)
  S->>H: SDP/ICE
  C<<->>H: ICE: host → srflx → relay (TURN) candidates; DTLS; OPAQUE over ctrl
```

ICE prefers direct paths, so two devices on one LAN connect directly even when they use IDs.

## Data channels *(planned)* — one PeerConnection per session

| Label | Reliability | Format | Carries |
|---|---|---|---|
| `ctrl` | reliable, ordered | JSON envelopes | auth, permissions, monitor list, keyboard hints, clipboard, chat, file offers |
| `input` | reliable, ordered | compact binary | keys, buttons, wheel, text commits |
| `motion` | unordered, `maxRetransmits: 0` | binary + sequence numbers | pointer and touch moves (stale packets dropped) |
| `file` | reliable, ordered | binary frames (transferId, chunkIndex, flags) | file chunks |

## Media *(planned)*

One video track per streamed monitor (default one). Controller-mic audio track only while the mic
button is on. Host system-audio track only when enabled (default OFF). libwebrtc negotiates codecs;
prefer hardware H.264, else VP8/VP9; screen-content hints; maintain-resolution degradation preference.

## Server responsibilities (and nothing else)

Device registration (Ed25519 challenge), Setu ID allocation, presence, connect-request relay, SDP/ICE
relay, TURN credentials, account APIs (devices, aliases). No media, no files, no clipboard data.
