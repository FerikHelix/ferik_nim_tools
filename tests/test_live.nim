## Optional machine-dependent smoke checks. Run with: nim c -r tests/test_live.nim
import std/[strutils, unittest]
import nim_wifi_toolkit/models/web
import nim_wifi_toolkit/services/[dashboard_service, discovery_service, http_service, inspection_service, network_service, wifi_service]

suite "live Windows services":
  test "localhost ping":
    let result = pingHost("127.0.0.1", 4000)
    check result.ok
    check result.value.reachable

  test "dashboard snapshot fails gracefully or returns data":
    let result = dashboardSnapshot(8000)
    check result.ok

  test "authorized bounded discovery":
    let result = discoverNetwork("127.0.0.1/32", true, 1500)
    check result.ok
    if result.ok: check result.value.len == 1

  test "WiFi scan fails gracefully or returns access points":
    let result = scanWifi(15_000)
    if result.ok:
      check result.value.len >= 0
    else:
      check result.error.message.len > 0

  test "HTTPS inspector":
    let result = inspectHttp(HttpRequestSpec(url: "https://example.com", httpMethod: "GET",
      timeoutMs: 10_000, followRedirects: true))
    check result.ok
    if result.ok: check result.value.status >= 200 and result.value.status < 500

  test "TLS certificate inspector":
    let result = inspectTls("example.com", 443, 12_000)
    if not result.ok: echo result.error.message, " ", result.error.detail
    check result.ok
    if result.ok: check "subject=" in result.value
