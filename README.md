# Car Scanner (desktop)

A desktop OBD-II scanner for Windows, Linux and macOS, and the open-source Rust library it is
built on, for cheap ELM327-compatible adapters (USB, Bluetooth and Wi-Fi). It is the desktop
sibling of the [Android app and Kotlin library](https://github.com/aL0NEW0LF/obd-kotlin).

> Work in progress: the project is set up (build, CI, releases), but no feature is implemented yet.

## What's in this repository

| Path | What it is |
| --- | --- |
| [`obd/`](obd/) | The OBD library, published on crates.io as [`obdii`](https://crates.io/crates/obdii): ELM327 driver, reply parser, decoders, transports and a simulator. A port of the Kotlin library. See [obd/README.md](obd/README.md). |
| [`app/`](app/) | The desktop app, written with [GPUI](https://www.gpui.rs/) (through `gpui-kit`), a client of the library. |

`obd/` is self-contained: it never depends on `app/`, and is released on its own, so you can use it
in your own projects.

## The app

Planned, following the Android app:

- **Connect**: USB and Bluetooth adapters (serial / COM ports), Bluetooth LE adapters, Wi-Fi
  adapters (192.168.0.10:35000 by default), and a demo adapter backed by the simulator, so you can
  try everything without a car.
- **Live**: a dashboard of live values with gauges and charts.
- **Codes**: stored, pending and permanent fault codes, with descriptions; clearing asks for
  confirmation first.
- **Trips**: record a trip and export it as CSV.
- **Console**: send raw ELM327 / OBD requests (e.g. `010C`).
- **Updates**: the app tells you when a new version is released and installs it in one click.

### Installing

Download the archive for your system from the
[latest release](https://github.com/aL0NEW0LF/car-scanner-desktop/releases/latest) and extract it:

| System | Archive | Run |
| --- | --- | --- |
| Windows (x64 / Arm) | `car-scanner-X.Y.Z-x86_64-pc-windows-msvc.zip` / `…-aarch64-pc-windows-msvc.zip` | `car-scanner.exe` |
| macOS (Apple silicon / Intel) | `car-scanner-X.Y.Z-aarch64-apple-darwin.zip` / `…-x86_64-apple-darwin.zip` | `Car Scanner.app` (move it to Applications) |
| Linux (x64 / Arm) | `car-scanner-X.Y.Z-x86_64-unknown-linux-gnu.tar.gz` / `…-aarch64-unknown-linux-gnu.tar.gz` | `car-scanner` |

Each release has a `SHA256SUMS` file to check the download.

**First launch.** The app isn't signed by a recognised publisher yet (see the
[code signing policy](#code-signing-policy)), so your system asks you to confirm once:

- **Windows**: on "Windows protected your PC", choose *More info*, then *Run anyway*.
- **macOS**: on "Apple could not verify…", choose *Done*, then open System Settings > Privacy &
  Security and choose *Open Anyway* next to Car Scanner.

Each archive includes `THIRD_PARTY_LICENSES.html`, the licenses of the open-source projects the app
is built with.

## The library

```toml
[dependencies]
obdii = "0.1"
```

API documentation: <https://docs.rs/obdii>. See [obd/README.md](obd/README.md).

## Building

You need Rust (through [rustup](https://rustup.rs/): it installs the version pinned in
`rust-toolchain.toml` by itself) and, for the app, your platform's native toolchain: on Windows,
Visual Studio Build Tools with the *Desktop development with C++* workload; on macOS, Xcode; on
Linux, the libraries listed in [`scripts/install-linux-deps.sh`](scripts/install-linux-deps.sh).

```shell
cargo run                  # the app, debug build
cargo run --release        # the app, optimized, what releases ship
cargo test --workspace     # tests of the library and the app
cargo doc -p obdii --open  # library API docs
```

The first build of the app compiles the whole GPUI stack and takes a few minutes. CI (GitHub
Actions) runs format, lint and tests on Windows, Linux and macOS, and the library's release checks,
on every push to `main` and on every pull request.

## Safety

Use the app while parked, or let a passenger use it. Requests that change the car's state (such as
clearing fault codes) are refused by the library unless explicitly enabled; the app asks before
clearing codes.

## Privacy

The app doesn't send any information over the network unless you ask it to. The one exception,
once in-app updates are added, is the update check: it asks this repository's GitHub Releases for
new versions, which gives GitHub the usual request data (your IP address, the app version), and it
can be turned off in the settings. Everything else stays between the app and your adapter.

The VIN is personal data in the EU, so redact it when you share logs, screenshots or trip files.

## Code signing policy

- **Windows**: the project is applying for free code signing for open-source projects from
  [SignPath Foundation](https://signpath.org). Until then, Windows releases are unsigned. Once
  approved, Windows releases will carry: *Free code signing provided by
  [SignPath.io](https://about.signpath.io), certificate by
  [SignPath Foundation](https://signpath.org)*.
- **macOS**: releases are ad-hoc signed, not yet signed with an Apple Developer ID or notarized.
- Only release builds made by this repository's GitHub Actions workflow from a tagged commit are
  signed, and every signing is approved by hand.
- Committers and reviewers: [aL0NEW0LF](https://github.com/aL0NEW0LF). Approvers:
  [aL0NEW0LF](https://github.com/aL0NEW0LF).
- Privacy: see [Privacy](#privacy) above.

## Contributing

Contributions are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) first. Everyone taking part is
expected to follow the [code of conduct](CODE_OF_CONDUCT.md).

Found a way to bypass the write guard, or another security issue? Report it privately, as
described in [SECURITY.md](SECURITY.md).

## License

[Apache License 2.0](LICENSE), for the app and the library. The library keeps its own copy in
[obd/LICENSE](obd/LICENSE), so the published crate carries it.
