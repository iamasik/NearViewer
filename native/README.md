# Native (Rust)

| Crate | Purpose | Status |
|---|---|---|
| `rust/setu_core` | Crypto core through flutter_rust_bridge 2.x: OPAQUE (`opaque-ke`), Ed25519, Argon2id, hashing | planned (P0 step 0.7) |
| `rust/setu_service_win` | Windows LocalSystem service (`windows-service` crate) for unattended access | planned (P12) |

Toolchain: Rust 1.100.1 (rustup, MSVC host) installed under `E:\DevTools` by `tools/bootstrap.ps1`.
Linking for Windows needs Visual Studio Build Tools (`tools/bootstrap-admin.ps1`).
Only vetted crates; no hand-rolled crypto (AGENTS.md rule 4).
