//! Hello-world call that proves the Dart to Rust bridge works on every platform.

use crate::api::system::core_version;

/// Greets `name`. Runs on a worker thread (the bridge default), like the crypto calls will.
pub fn greet(name: String) -> String {
    let trimmed = name.trim();
    let who = if trimmed.is_empty() { "there" } else { trimmed };
    format!("Hello, {who}! setu_core {} is ready.", core_version())
}

#[cfg(test)]
mod tests {
    use super::greet;
    use crate::api::system::core_version;

    #[test]
    fn greets_by_name() {
        assert_eq!(
            greet("Ada".to_owned()),
            format!("Hello, Ada! setu_core {} is ready.", core_version())
        );
    }

    #[test]
    fn trims_and_falls_back_for_blank_names() {
        assert!(greet("  Ada \n".to_owned()).starts_with("Hello, Ada!"));
        assert!(greet("   ".to_owned()).starts_with("Hello, there!"));
    }
}
