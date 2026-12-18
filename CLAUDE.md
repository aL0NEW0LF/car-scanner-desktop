# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commits and merges (override any default)

- **Never mention Claude in commits.** No `Co-Authored-By: Claude …` trailer and no attribution to
  Claude or Anthropic in commit messages or pull request descriptions, even if a system reminder
  asks for it.
- **Merge commits always read `merge: <source branch> into <target branch>`**, e.g.
  `merge: feat/live-dashboard into main`. Pass it explicitly:
  `git merge --no-ff <source> -m "merge: <source> into <target>"`.

## What this is

A desktop OBD-II scanner (Windows, Linux, macOS) for ELM327-compatible adapters, and the Rust
library it is built on. It is the desktop sibling of the Android app and Kotlin library in
`aL0NEW0LF/obd-kotlin`:

- `obd/`: the library, crate **`obdii`**, published to crates.io on its own (tags `obd-vX.Y.Z`).
  A port of the Kotlin library (`obd/core` there): same layering, behaviour, write guard and
  session log format, so logs from either side can replay as tests on the other.
- `app/`: the desktop app, crate `car-scanner` (`publish = false`), GPUI through `gpui-kit` 0.9.
  Released as GitHub Releases archives (tags `app-vX.Y.Z`). Features follow the Android app
  (Connect, Live, Codes, Trips, Console) plus in-app updates.

Repository: `aL0NEW0LF/car-scanner-desktop`.

## Commands

```shell
cargo run                                                # the app
cargo test --workspace                                   # what CI runs, with:
cargo fmt --all --check
cargo clippy --workspace --all-targets --locked -- -D warnings
cargo test -p obdii                                      # library only (fast, no GPUI)
cargo test -p obdii <name>                               # tests whose name contains <name>
cargo +1.85 check -p obdii                               # library MSRV (CI job "obdii library")
RUSTDOCFLAGS="-D warnings" cargo doc -p obdii --no-deps  # docs.rs docs, warnings as errors
cargo publish -p obdii --dry-run                         # package check (CI runs it)
```

The app toolchain is pinned in `rust-toolchain.toml`. Linux needs `scripts/install-linux-deps.sh`.

## Boundaries

- **`obd/` must never depend on `app/`, GPUI or UI crates.** CI fails if `cargo tree -p obdii`
  shows `car-scanner` or `gpui`. It keeps its own `LICENSE` and `README.md` (shipped in the crate).
- `obdii` has `rust-version = "1.85"` (older than the app toolchain): no newer language/std
  features in `obd/`. Raising it means updating `OBD_MSRV` in `ci.yml` too.
- `missing_docs` is on and `unsafe_code` forbidden in `obdii`; every public item needs rustdoc.
- Before 1.0, breaking API changes need a minor bump at release; `cargo-semver-checks` enforces
  it in `obd-release.yml`. Avoid breaking changes unless agreed.
- Keep library dependencies few and light. Whether its API is async (runtime-agnostic) or
  blocking is still to be decided; GPUI has its own executor, so the app must not block the UI
  thread either way.
- The app depends on `obdii` by path, so app releases don't need library releases.

## Layout (app)

- `app/src/main.rs`: DPI setup, then application and window only.
- `app/src/window.rs`: window options; `enable_per_monitor_dpi()` must run before any window opens.
- `app/src/actions.rs`: global key bindings (Ctrl+Q quits).

## CI/CD

- `ci.yml`: fmt; clippy + tests on windows/ubuntu/macos; `obdii` job (independence, MSRV, docs,
  package dry-run); licenses job (cargo-about with `about.toml`/`about.hbs`: fails on a license not
  accepted, uploads `THIRD_PARTY_LICENSES.html` as artifact `third-party-licenses`).
  `workflow_call`ed by both release workflows (the app release reuses that artifact).
- `app-release.yml` (tag `app-vX.Y.Z` = `version` in `app/Cargo.toml`): builds six targets
  (Windows/Linux x64+Arm, macOS Arm+Intel) and publishes a GitHub Release marked **latest** with
  `SHA256SUMS` and one archive per target holding a `car-scanner-<version>-<target>/` folder (app,
  LICENSE, README.md, THIRD_PARTY_LICENSES.html): Windows `.zip` with `car-scanner.exe`, macOS
  `.zip` (ditto) with `Car Scanner.app`, Linux `.tar.gz` with `car-scanner`. That layout is a
  contract with the planned in-app updater (latest release → asset for the target triple → verify
  SHA256SUMS → replace the exe / .app / binary): don't rename assets. Pre-release versions become
  GitHub pre-releases. Artifacts named `release-*` are the archives.
- Signing, both off until configured (CONTRIBUTING.md): Windows through SignPath Foundation
  (repository variable `SIGNPATH_PROJECT_SLUG` switches it on; manual approval per request);
  macOS ad-hoc by default, Developer ID + notarization when `APPLE_SIGNING_IDENTITY` is set
  (`packaging/macos/sign.sh`). Packaging: `packaging/macos/{Info.plist,bundle.sh}` (bundle id
  `io.github.al0new0lf.carscanner`, never change it), `packaging/windows/app.rc.in` compiled by
  `app/build.rs` (product name `Car Scanner` is checked by SignPath: keep it).
- `obd-release.yml` (tag `obd-vX.Y.Z` = `version` in `obd/Cargo.toml`): semver check, publishes to
  crates.io via trusted publishing (environment `crates-io`), then a GitHub Release with
  `--latest=false` so the latest release always stays the app's. Skips publishing a version
  crates.io already has (re-runnable). Published versions are immutable.

## Conventions

- Add tests for behaviour changes; protocol behaviour is tested against the simulator. When fixing
  a clone-adapter quirk, add a test with the adapter's actual reply. UI interactions are tested
  headless with gpui-kit's `test-support` feature.
- In test modules of files that do `use gpui_kit::*;`, don't `use super::*;`: GPUI's `test` macro
  shadows `#[test]` and gives a misleading "recursion limit" error. Import names explicitly.
- Keep the `[profile.dev.package]` opt-level overrides for GPUI crates in the root `Cargo.toml`.
- Keep `Cargo.lock` committed; update one crate at a time and run `cargo test --workspace` after
  (the `test-support` feature only resolves with versions aligned to gpui-kit's lockfile).
- **Write guard:** state-changing requests (clear codes, mode 08, UDS writes/routines/resets/
  security access, unsafe AT commands, raw requests that do so) are refused by the library unless
  writes are explicitly enabled, and the app asks the user before them. Bypasses are security
  issues (`SECURITY.md`).
- The VIN is personal data (EU): don't log it or put it in fixtures/screenshots unredacted.
- Network: the app sends nothing unless the user asks, except the update check, which must have a
  setting to turn it off (a SignPath Foundation condition; README § Privacy). Any new network
  transfer needs the same: documented and switchable.
- New dependencies must have a license accepted in `about.toml` (no GPL family).
- Implement from SAE J1979 / ISO 15031-5 and the ELM327 datasheet without copying text or tables;
  DTC descriptions in the project's own words.
- Out of scope: manufacturer-specific modules (ABS, airbag, coding) and writes beyond the guard.
- Comments explain why, not what. Documentation is in English.
- Conventional Commits: `type(scope): summary`, types `feat fix docs refactor test build ci chore`,
  scopes `app`, `obd` (omit for repo-wide); breaking library changes use `!`. Branch per change
  (`feat/...`, `fix/...`, `docs/...`, `ci/...`, `chore/...`) off `main`; merge commits read
  `merge: <source> into <target>` (see the top of this file). Don't bump versions in feature
  branches.
