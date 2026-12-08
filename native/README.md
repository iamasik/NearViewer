# Native (Rust)

| Crate | Purpose | Status |
|---|---|---|
| `rust/setu_core` | Core through flutter_rust_bridge 2.13: hello + version now; OPAQUE (`opaque-ke`), Ed25519, Argon2id, hashing later | P0: built by the Native Assets hook in `packages/setu_core` (ADR-0013) |
| `rust/setu_service_win` | Windows LocalSystem service (`windows-service` crate) for unattended access | planned (P12) |

Toolchain: Rust 1.100.1 (rustup, MSVC host) installed under `E:\DevTools` by `tools/bootstrap.ps1`;
`rust-toolchain.toml` in each crate pins the exact version and targets. Linking for Windows needs
Visual Studio Build Tools (`tools/bootstrap-admin.ps1`); Android uses the pinned NDK.

Checks (also in CI and `tools/check.ps1`), run inside the crate:
`cargo fmt --check`, `cargo clippy --all-targets --locked -- -D warnings`, `cargo test --locked`.

After changing `src/api/`: `cd packages/setu_core; flutter_rust_bridge_codegen generate` and commit
the regenerated files (`src/frb_generated.rs` and `packages/setu_core/lib/src/rust/`).
Only vetted crates; no hand-rolled crypto (AGENTS.md rule 4).
