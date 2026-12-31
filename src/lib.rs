#![cfg_attr(target_arch = "wasm32", no_std)]

extern crate alloc;

use alloc::string::String;

use happyview_plugin_sdk::{
    json, library_plugin, ApiExport, ApiSurface, CallContext, PluginError, PluginInfo, Value,
};

library_plugin! {
    info: info(),
    surface: surface,
    call: dispatch,
}

fn info() -> PluginInfo {
    PluginInfo::new("example-slugify", "Slugify", "0.1.0")
}

fn surface() -> ApiSurface {
    ApiSurface::new("example.slugify")
        .describe("Turns text into a URL slug")
        .export(
            ApiExport::function("slugify")
                .describe("Lowercases the text and joins its words with hyphens")
                .param("text", "string", "The text to turn into a slug")
                .returns(json!("string")),
        )
}

fn dispatch(function: &str, args: &[Value], _ctx: &CallContext) -> Result<Value, PluginError> {
    match function {
        "slugify" => {
            let text = args
                .first()
                .and_then(Value::as_str)
                .ok_or_else(|| PluginError::bad_input("slugify takes one string"))?;
            Ok(Value::String(slugify(text)))
        }
        other => Err(PluginError::unknown_function(other)),
    }
}

fn slugify(text: &str) -> String {
    let mut slug = String::with_capacity(text.len());
    let mut gap = false;
    for c in text.chars() {
        if c.is_alphanumeric() {
            if gap && !slug.is_empty() {
                slug.push('-');
            }
            gap = false;
            slug.extend(c.to_lowercase());
        } else {
            gap = true;
        }
    }
    slug
}

#[cfg(test)]
mod tests {
    use super::*;
    use happyview_plugin_sdk::serde_json;

    #[test]
    fn joins_words_with_hyphens() {
        assert_eq!(slugify("  Hello, World!  "), "hello-world");
        assert_eq!(slugify("Crème brûlée"), "crème-brûlée");
        assert_eq!(slugify("--"), "");
    }

    #[test]
    fn refuses_a_missing_argument() {
        let err = dispatch("slugify", &[], &CallContext::default()).unwrap_err();
        assert_eq!(err.code, "BAD_INPUT");
    }

    #[test]
    fn refuses_an_unknown_function() {
        let err = dispatch("shout", &[], &CallContext::default()).unwrap_err();
        assert_eq!(err.code, "UNKNOWN_FUNCTION");
    }

    #[test]
    fn the_surface_parses() {
        happyview_plugin_sdk::declarations::assert_surface_parses(&surface());
    }

    #[test]
    fn matches_the_manifest() {
        let manifest: Value = serde_json::from_str(include_str!("../manifest.json")).unwrap();
        assert_eq!(manifest["id"], info().id.as_str());
        assert_eq!(manifest["name"], info().name.as_str());
        assert_eq!(manifest["namespace"], surface().namespace.as_str());
    }
}
