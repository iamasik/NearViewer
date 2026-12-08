//! Native core of Setu (brand: NearViewer), exposed to Dart through flutter_rust_bridge.
//!
//! Only `crate::api` is bridged. Crypto (OPAQUE, Ed25519, Argon2id) arrives in later phases and
//! must use vetted crates only (AGENTS.md rule 4).

pub mod api;

// Generated FFI glue: the only place where unsafe code is allowed.
#[allow(unsafe_code, clippy::all)]
mod frb_generated;
