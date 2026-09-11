# Package
version       = "0.1.0"
author        = "NIM WiFi Toolkit contributors"
description   = "Native WiFi diagnostics and authorized network analysis toolkit"
license       = "MIT"
srcDir        = "src"
bin           = @["nim_wifi_toolkit"]

# Dependencies
requires "https://github.com/neroist/uing >= 0.8.2"
requires "nimcrypto >= 0.6.0"

task test, "Run unit tests":
  exec "nim c -r tests/test_all.nim"

task debug, "Build a debug executable":
  exec "nim c -o:build/nim_wifi_toolkit_debug.exe src/nim_wifi_toolkit.nim"

task release, "Build an optimized Windows GUI executable":
  when defined(windows):
    exec "nim c -d:release --app:gui -o:dist/nim_wifi_toolkit.exe src/nim_wifi_toolkit.nim"
  else:
    exec "nim c -d:release -o:dist/nim_wifi_toolkit src/nim_wifi_toolkit.nim"
