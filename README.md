# NIM WiFi Toolkit

NIM WiFi Toolkit is a lightweight native desktop application for WiFi diagnostics,
network inspection, local discovery, and non-destructive authorized security testing.
It is written entirely in Nim and uses
[`neroist/uing`](https://github.com/neroist/uing) / `libui-ng`; it does not contain a
browser frontend or a Python runtime.

## Features

- Connection dashboard and passive WiFi scanner
- 2.4/5 GHz channel congestion estimates
- Ping, traceroute, DNS, reverse DNS, routes, interfaces, neighbor table, subnet
  calculation, and single-port TCP connectivity testing
- Authorized IPv4 discovery with a hard 4,096-address limit
- HTTP, security header, TLS certificate, DNS, URL, CORS, cookie, and JWT inspection
- Encoding, hashing, UUID, random-string, JSON, timestamp, CIDR, and MAC utilities
- Local SQLite history with redaction and 1 MiB HTTP text-body limits
- Dark, light, and system appearance settings
- Four background workers so network activity does not block the UI

## Requirements

### Windows 10/11

- Nim 2.2 or newer and Nimble
- MinGW-w64 (the compiler shipped with Nim/Choosenim is suitable)
- OpenSSL 3 runtime for HTTPS/TLS features; the packaging script can copy it from a
  local Git for Windows installation

### Linux

- Nim 2.2 or newer and Nimble
- GTK 3 development/runtime packages
- NetworkManager (`nmcli`), `iproute2`, ping/traceroute, SQLite 3, and OpenSSL 3

Ubuntu/Debian example:

```sh
sudo apt install build-essential libgtk-3-dev network-manager iproute2 iputils-ping traceroute libsqlite3-0 libssl3
```

## Setup and Run

```sh
nimble install -y
nimble setup -y
nimble debug
./build/nim_wifi_toolkit_debug
```

On Windows, run `build\nim_wifi_toolkit_debug.exe`.

Run automated checks:

```sh
nimble test
nim c -r tests/test_live.nim
```

The live tests use the current machine's network state and therefore are kept
separate from deterministic unit tests.

## Release Build

```powershell
powershell -ExecutionPolicy Bypass -File packaging/build-windows.ps1
```

This produces a GUI-subsystem executable in `dist/`, embeds static `libui-ng`, and
copies locally available OpenSSL runtime libraries. Code signing and an installer are
intentionally left to the release process.

Linux release build:

```sh
nimble release
```

## Local Data

Settings, SQLite history, and logs use OS application-data directories rather than
the project directory. On Windows these are below `%APPDATA%\nim-wifi-toolkit` and
`%LOCALAPPDATA%\nim-wifi-toolkit`. History remains until manually cleared.

Sensitive request headers (`Authorization`, `Cookie`, and `Proxy-Authorization`) are
not persisted unless the corresponding setting is explicitly enabled. Recognizable
secret-like JSON/form/query fields are redacted. Binary HTTP bodies are not stored.

## Safety and Authorized Use

Use the application only on systems and networks you own or are explicitly permitted
to test. Non-local discovery requires an authorization confirmation for each run.
The project deliberately excludes credential attacks, WiFi password or handshake
cracking, deauthentication, evil-twin automation, brute force, exploit automation,
malware, stealth/evasion, and multi-port scanning.

## Platform Notes and Limitations

- Windows WiFi data uses safe operating-system commands and PowerShell structured
  output; adapters disabled by policy may not expose scan results.
- Linux support currently targets NetworkManager-based desktops.
- MAC addresses are normally available only for devices on the same layer-2 network.
- TLS inspection requires the `openssl` executable; a missing executable is reported
  as a feature-specific error without crashing the app.
- Custom-drawn banners have native-quality rendering, while text editors remain native
  for clipboard, IME, caret, and selection behavior.
- Custom-rendered regions have more limited screen-reader semantics than native edit
  controls.

## Development Layout

- `src/nim_wifi_toolkit/models`: typed domain objects and errors
- `src/nim_wifi_toolkit/services`: platform-neutral diagnostics and inspectors
- `src/nim_wifi_toolkit/workers`: cancellable worker pool and UI dispatch
- `src/nim_wifi_toolkit/storage`: SQLite history
- `src/nim_wifi_toolkit/ui`: UIng pages, native controls, and themed drawing
- `src/nim_wifi_toolkit/utils`: validation, security, channel, and codec logic

## License

MIT. Third-party components retain their respective licenses.
