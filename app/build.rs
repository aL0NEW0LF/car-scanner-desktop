//! Embeds the Windows resources (version information) in car-scanner.exe.
//! See packaging/windows/app.rc.in.

use std::env;
use std::fs;
use std::path::PathBuf;

const TEMPLATE: &str = "../packaging/windows/app.rc.in";

fn main() {
    println!("cargo:rerun-if-changed={TEMPLATE}");
    if env::var("CARGO_CFG_TARGET_OS").as_deref() != Ok("windows") {
        return;
    }

    let version = env::var("CARGO_PKG_VERSION").expect("CARGO_PKG_VERSION");
    // Windows wants four numbers: 0.2.0-rc.1 becomes 0,2,0,0.
    let numbers = ["MAJOR", "MINOR", "PATCH"]
        .map(|part| env::var(format!("CARGO_PKG_VERSION_{part}")).expect("version part"))
        .join(",")
        + ",0";

    let rc = fs::read_to_string(TEMPLATE)
        .expect("read packaging/windows/app.rc.in")
        .replace("@VERSION_NUMBERS@", &numbers)
        .replace("@VERSION@", &version);
    let out = PathBuf::from(env::var("OUT_DIR").expect("OUT_DIR")).join("app.rc");
    fs::write(&out, rc).expect("write app.rc");

    embed_resource::compile(&out, embed_resource::NONE)
        .manifest_optional()
        .expect("compile the Windows resources (needs rc.exe from the Windows SDK)");
}
