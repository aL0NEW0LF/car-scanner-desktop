## What and why

<!-- What does this change, and why? Link the issue: "Fixes #123". -->

## How it was tested

<!-- Unit and UI tests, the simulator, or a real car and adapter (which ones, on which OS). -->

## Checklist

- [ ] `cargo fmt --all --check`, `cargo clippy --workspace --all-targets -- -D warnings` and `cargo test --workspace` pass locally
- [ ] Commit messages follow Conventional Commits (`type(scope): summary`)
- [ ] Tests added or updated for behaviour changes
- [ ] `Cargo.lock` only changed by the dependency updates this PR needs (not regenerated)
- [ ] `obd/` still doesn't depend on `app/` or GPUI, and builds on its MSRV (Rust 1.85)
- [ ] Public library API changed: rustdoc and `obd/README.md` updated; breaking changes agreed in an issue
- [ ] Anything that changes the car's state stays behind the write guard and asks the user in the app
- [ ] No VIN or other personal data in code, tests, screenshots or logs
