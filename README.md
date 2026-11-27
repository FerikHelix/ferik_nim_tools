# NIM WiFi Toolkit

A native desktop app, written in Nim, for WiFi diagnostics and network checks: WiFi scanning, ping, DNS, IPv4 discovery, HTTP and TLS inspection, and small encoding tools. The GUI uses `uing` (Nim bindings for `libui-ng`), so there is no browser front end.

The repository is `ferik_nim_tools`. The Nim package inside it is `nim_wifi_toolkit`.

> **Status:** incomplete on GitHub. The module folder `src/nim_wifi_toolkit/` is not in the repository, because a `.gitignore` rule matches it (see [Known issues](#known-issues)). A fresh clone does not compile, and the only CI run (first commit) failed. This README describes what the committed files show.

---

## Tech stack

| Area | Technology |
|---|---|
| Language | Nim 2.2 (CI uses `2.2.x`), ORC memory management, threads on |
| GUI | `uing` 0.8.2 (from `https://github.com/neroist/uing`), which wraps `libui-ng` |
| Hashing | `nimcrypto` 0.7.3 |
| TLS | Nim `-d:ssl` (OpenSSL 3 at run time) |
| Storage | SQLite (local history) |
| Platforms | Windows and Linux (CI matrix: `windows-latest`, `ubuntu-latest`) |

Versions are locked in `nimble.lock`.

---

## Prerequisites

| Platform | Needed |
|---|---|
| All | Nim 2.2 and Nimble |
| Windows | 64-bit MinGW-w64. `config.nims` forces `--cpu:amd64` on Windows. |
| Windows | OpenSSL 3 DLLs (`libssl-3-x64.dll`, `libcrypto-3-x64.dll`) for HTTPS and TLS features |
| Linux | GTK 3 development files and SQLite 3. CI installs `libgtk-3-dev libsqlite3-0 xvfb`. |

---

## Getting started

These steps work only after the missing source folder is committed (see the status note above).

```bash
# 1. Install dependencies from nimble.lock
nimble install -y --depsOnly

# 2. Run the unit tests
nimble test

# 3. Build a debug executable
nimble debug

# 4. Run it
./build/nim_wifi_toolkit_debug.exe
```

No configuration file or environment variable is needed to run the app.

---

## Configuration

| Name | Where it comes from | Used for |
|---|---|---|
| `NIM_WIFI_TOOLKIT_SMOKE_TEST` | Environment variable | When set to `1`, the app runs a navigation smoke test (`runNavigationSmokeTest`) instead of the normal UI loop |
| `config.nims` | Repository root | Compiler switches: `--threads:on`, `--mm:orc`, `-d:ssl`, `--path:src`, `--cpu:amd64` on Windows, `--opt:speed` and `-d:strip` for release builds |

---

## Commands

| Command | What it does |
|---|---|
| `nimble install -y --depsOnly` | Install `uing` and `nimcrypto` |
| `nimble test` | Run `tests/test_all.nim` (unit tests) |
| `nim c -r tests/test_live.nim` | Run the live tests against the real network (optional) |
| `nimble debug` | Build `build/nim_wifi_toolkit_debug.exe` |
| `nimble release` | Windows: build `dist/nim_wifi_toolkit.exe` as a GUI app. Linux: build `dist/nim_wifi_toolkit`. |
| `powershell -ExecutionPolicy Bypass -File packaging/build-windows.ps1` | Windows release build into `dist/`, plus OpenSSL DLLs and `LICENSE` |

---

## Project structure

```text
src/
├── nim_wifi_toolkit.nim         # Entry point: paths, settings, history store, main window
└── nim_wifi_toolkit/            # NOT in the repository (ignored by .gitignore)
    ├── app/                     # paths, settings
    ├── models/                  # history, network, web types
    ├── services/                # wifi, network, dashboard, discovery, http, inspection
    ├── storage/                 # SQLite history store
    ├── ui/                      # main window
    └── utils/                   # validators, security, channel_analysis, codec
tests/
├── test_all.nim                 # Unit tests (no network)
└── test_live.nim                # Live tests that use the current machine's network
packaging/
└── build-windows.ps1            # Windows release build script
.github/workflows/ci.yml         # Tests and compile on Windows and Ubuntu
config.nims                      # Compiler switches
nim_wifi_toolkit.nimble          # Package, dependencies and tasks (test, debug, release)
nimble.lock                      # Locked dependency versions
```

The module names under `src/nim_wifi_toolkit/` come from the `import` lines in the entry point and the tests.

---

## How it works

1. `main()` resolves the app's data paths and loads the settings.
2. It opens the SQLite history store. If that fails, the app still starts, without history.
3. It starts `uing` and builds the main window.
4. It runs the UI loop, or the navigation smoke test when `NIM_WIFI_TOOLKIT_SMOKE_TEST=1`.

### Features shown by the tests

| Area | What the tests call |
|---|---|
| Validation | IPv4 and CIDR parsing. Discovery ranges are limited to `/20` (4,096 addresses); `/19` is rejected. |
| Redaction | Sensitive headers such as `Authorization` and secret JSON fields such as `password` become `[REDACTED]` |
| WiFi channels | Frequency to channel (2412 → 1, 2484 → 14, 5180 → 36) and a channel suggestion for the 2.4 GHz band |
| WiFi scan (Windows) | Parses the `SSID` / `BSSID` / `Signal` / `Channel` text output of the Windows WiFi tools |
| Codecs | Base64, hex, MD5 and SHA-256 hashes, and JWT decoding. JWT signatures are **not** verified. |
| HTTP | Security header check (six findings). The explanation text is in Indonesian. |
| History | Insert, query by category, and clear in SQLite |
| Live checks | Ping, dashboard snapshot, IPv4 discovery, WiFi scan, HTTPS request, TLS certificate |

---

## Data

The app keeps a local SQLite history of checks (category, time, title, target, summary). The tests show that entries can be queried and cleared by category. The location of the database and settings files is set in `app/paths`, which is not in the repository.

---

## Testing

```bash
nimble test                    # same as: nim c -r tests/test_all.nim
nim c -r tests/test_live.nim   # optional, needs a real network
```

| File | Covers | Needs network |
|---|---|---|
| `tests/test_all.nim` | Validation, redaction, channel analysis, codecs, WiFi output parser, security header check, SQLite history | No |
| `tests/test_live.nim` | Ping to `127.0.0.1`, dashboard snapshot, discovery of `127.0.0.1/32`, WiFi scan, HTTPS to `example.com`, TLS to `example.com:443` | Yes |

CI runs only `test_all.nim`, then compiles `src/nim_wifi_toolkit.nim`.

---

## Release

Windows:

```powershell
powershell -ExecutionPolicy Bypass -File packaging/build-windows.ps1
```

The script builds `dist/nim_wifi_toolkit.exe` as a GUI app. It copies `libssl-3-x64.dll` and `libcrypto-3-x64.dll` from the first folder it finds: the Git for Windows `mingw64\bin` folder, or the OpenSSL-Win64 `bin` folder, both under `C:\Program Files`. It also copies `LICENSE`. There is no installer and no code signing.

Linux:

```bash
nimble release
```

There is no release workflow. CI only tests and compiles.

---

## Known issues

- ⚠️ **The source folder is not committed.** `.gitignore` has the line `nim_wifi_toolkit` with no leading slash. It is meant to ignore the Linux binary in the root, but it also matches `src/nim_wifi_toolkit/`. To fix it, change the line to `/nim_wifi_toolkit`, then run `git add src/nim_wifi_toolkit` and commit.
- **CI fails** for the same reason: the imports in `src/nim_wifi_toolkit.nim` and `tests/test_all.nim` cannot be found.
- **The debug build has an `.exe` name on Linux too.** `nimble debug` always writes `build/nim_wifi_toolkit_debug.exe`.
- **OpenSSL DLLs are optional in the Windows package.** If neither OpenSSL folder exists, `build-windows.ps1` still finishes, but the `dist/` folder has no OpenSSL DLLs and HTTPS and TLS features will not work.
- **Live tests depend on the machine.** They need network access, and the WiFi test needs a WiFi adapter.

---

## License

MIT. See [LICENSE](LICENSE).
