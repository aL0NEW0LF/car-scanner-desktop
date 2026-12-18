# Security policy

This project talks to cars. Besides ordinary software vulnerabilities, a "security" issue here is
anything that could change a car's state without the user meaning to.

## What to report privately

- A way to bypass the library's write guard: a request that changes the car's state (clearing
  codes, mode 08, UDS writes, routines, resets, security access) that gets sent without writes
  being explicitly enabled, for example through raw requests or the adapter driver.
- The app sending a state-changing request without asking the user first, including from the
  console.
- The updater installing anything other than an official release of this repository: for example
  a download that isn't checked against the release's `SHA256SUMS`, or that comes from somewhere
  else than this repository's GitHub Releases.
- The app or library sending data off the computer (other than the app checking GitHub for new
  releases), or leaving the VIN, trip files or logs where other users of the computer can read
  them.

Ordinary bugs (wrong values, crashes, adapters that don't connect) are not security issues: open a
normal issue.

## How to report

Use GitHub's private vulnerability reporting: on the repository page, go to **Security** >
**Report a vulnerability**. Don't open a public issue for these.

Please include the affected part (`app` or the `obdii` library), the version or commit, your
operating system, and steps to reproduce. Reproducing with the simulator is preferred; don't test
write-guard bypasses on a car you depend on. Redact your VIN.

You'll get an answer as soon as possible. This is a spare-time project, so there's no fixed
response time. Once a fix is released, the report can be published with credit to you if you want.

## Supported versions

The project is before 1.0. Only the latest release of the app, the latest release of the library,
and `main` get fixes.
