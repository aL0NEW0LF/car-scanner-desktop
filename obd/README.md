# obdii

> Work in progress: nothing is implemented yet.

A Rust library for talking to cars through ELM327-compatible OBD-II adapters (USB, Bluetooth,
Wi-Fi), built for the quirks of cheap clone adapters. It is a port of the
[Kotlin OBD library](https://github.com/aL0NEW0LF/obd-kotlin) and powers the
[Car Scanner desktop app](https://github.com/aL0NEW0LF/car-scanner-desktop), but it has no
dependency on the app and can be used on its own.

## Planned

- ELM327 driver that serializes commands and stays in sync after timeouts (no replies shifted by
  one).
- Reply parsing per ECU, CAN ISO-TP multi-frame reassembly, "response pending" handling.
- Protocol detection, supported PIDs, VIN.
- Live values (mode 01), fault codes (modes 03, 07, 0A) with descriptions, freeze frame (mode 02),
  readiness monitors.
- A write guard: requests that change the car's state (clearing codes and similar) are refused
  unless explicitly enabled.
- Transports: serial (USB and Bluetooth COM ports), TCP (Wi-Fi adapters), Bluetooth LE.
- Session recording and replay, and a simulated ELM327 + engine ECU to develop and test without a
  car.

## Installation

```toml
[dependencies]
obdii = "0.1"
```

API documentation: <https://docs.rs/obdii>.

## Safety

Use it while parked. Requests that change the car's state must stay behind the write guard, and
an application should ask its user before enabling them.

## License

[Apache License 2.0](LICENSE).
