//! The plugin's backend. The panel (src/index.tsx) calls these methods with `callable` from @decky/api.
//! What the library offers: https://github.com/DeckyReloaded/decky-reloaded/blob/main/docs/plugins/rust.md

use std::cell::RefCell;
use std::rc::Rc;

use drl_plugin::{Event, Plugin, Settings, emit, info, json};

fn plugin() -> Plugin {
    let settings = Rc::new(RefCell::new(Settings::open("settings")));
    Plugin::new()
        .method("add", |args| async move {
            match (
                args.first().and_then(|a| a.as_f64()),
                args.get(1).and_then(|b| b.as_f64()),
            ) {
                (Some(a), Some(b)) => Ok(json!(a + b)),
                _ => Err("add takes two numbers".to_owned()),
            }
        })
        // counts its calls in the plugin's settings, which keep it over restarts and updates
        .method("count", move |_| {
            let settings = settings.clone();
            async move {
                let mut settings = settings.borrow_mut();
                let count = settings.get("count").and_then(|c| c.as_u64()).unwrap_or(0) + 1;
                settings.set("count", count).map_err(|e| e.to_string())?;
                Ok(json!(count))
            }
        })
        .on_main(|| async { info!("started") })
        // only DeckyReloaded sends these; on Decky Loader they never come
        .on_event(|event| async move {
            if let Event::GameStart(app) = event {
                emit("game_start", vec![json!(app)]);
            }
        })
        .on_unload(|| async { info!("stopping") })
}

fn main() {
    plugin().run()
}

#[cfg(test)]
mod tests {
    use super::*;

    // `Plugin::call` runs a method as the panel would, without a device or a loader.
    #[test]
    fn adds() {
        assert_eq!(
            plugin().call("add", vec![json!(2), json!(0.5)]),
            Ok(json!(2.5))
        );
        assert!(plugin().call("add", vec![json!("x")]).is_err());
    }
}
