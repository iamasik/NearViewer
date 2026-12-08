//! Library lifecycle and build information.

/// Runs once when Dart initializes the library: panic hook and default logging.
#[flutter_rust_bridge::frb(init)]
pub fn init_app() {
    flutter_rust_bridge::setup_default_user_utils();
}

/// Version of this crate, for diagnostics in the app.
#[flutter_rust_bridge::frb(sync)]
pub fn core_version() -> String {
    env!("CARGO_PKG_VERSION").to_owned()
}

#[cfg(test)]
mod tests {
    use super::core_version;

    #[test]
    fn version_is_semver() {
        let version = core_version();
        let parts: Vec<&str> = version.split('.').collect();
        assert_eq!(parts.len(), 3, "unexpected version {version}");
        assert!(parts.iter().all(|part| part.parse::<u32>().is_ok()));
    }
}
