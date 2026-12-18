// No console window behind the app in release builds.
#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

mod actions;
mod window;

use gpui_kit::prelude::*;
use gpui_kit::{AppContext, Context, Window, application, div, open_window};

struct Root;

impl Render for Root {
    fn render(&mut self, _window: &mut Window, _cx: &mut Context<Self>) -> impl IntoElement {
        div()
            .size_full()
            .flex()
            .items_center()
            .justify_center()
            .child("Car Scanner")
    }
}

fn main() {
    // Must run before any window is created, see window.rs.
    window::enable_per_monitor_dpi();

    application()
        .with_assets(gpui_kit::assets::Assets)
        .run(|cx| {
            gpui_kit::init(cx);
            actions::init(cx);

            open_window(window::options(cx), cx, |_window, cx| cx.new(|_| Root))
                .expect("failed to open the main window");
        });
}
