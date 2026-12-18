//! Global keyboard actions.

use gpui_kit::{App, KeyBinding};

gpui_kit::actions!(car_scanner, [Quit]);

pub fn init(cx: &mut App) {
    cx.on_action(|_: &Quit, cx| cx.quit());
    cx.bind_keys([KeyBinding::new("ctrl-q", Quit, None)]);
}
