import std/[os, strutils, times, unittest]
import nim_wifi_toolkit/utils/[validators, security, channel_analysis, codec]
import nim_wifi_toolkit/models/[history, network, web]
import nim_wifi_toolkit/services/[http_service, wifi_service]
import nim_wifi_toolkit/storage/history_store

suite "validation":
  test "IPv4 and CIDR parsing":
    check parseIpv4("192.168.1.1").ok
    check not parseIpv4("999.1.1.1").ok
    let cidr = parseCidr("192.168.1.40/24", true)
    check cidr.ok
    check formatIpv4(cidr.value.network) == "192.168.1.0"
    check cidr.value.hostCount == 254

  test "discovery range cap":
    check parseCidr("10.0.0.0/20", true).ok
    check not parseCidr("10.0.0.0/19", true).ok

suite "security":
  test "sensitive headers are redacted":
    let headers: seq[HeaderPair] = @[("Authorization", "Bearer secret"), ("Accept", "application/json")]
    let clean = redactHeaders(headers)
    check clean[0].value == "[REDACTED]"
    check clean[1].value == "application/json"

  test "JSON secret fields are redacted":
    let clean = redactBody("{\"username\":\"nim\",\"password\":\"secret\"}", "application/json")
    check "secret" notin clean
    check "[REDACTED]" in clean

suite "channel analysis":
  test "maps common frequencies":
    check frequencyToChannel(2412) == 1
    check frequencyToChannel(2484) == 14
    check frequencyToChannel(5180) == 36

  test "prefers uncongested 2.4 GHz channel":
    let aps = @[
      AccessPoint(ssid: "a", channel: 1, band: wb24Ghz, rssiDbm: -40),
      AccessPoint(ssid: "b", channel: 6, band: wb24Ghz, rssiDbm: -55)
    ]
    check recommendChannel(aps, wb24Ghz).channel == 11

suite "codecs":
  test "encoding round trips":
    check base64Decode(base64Encode("NIM WiFi")).value == "NIM WiFi"
    check hexDecode(hexEncode("NIM")).value == "NIM"

  test "JWT decode never verifies signature":
    let decoded = decodeJwt("eyJhbGciOiJub25lIn0.eyJzdWIiOiIxIn0.signature")
    check decoded.validStructure
    check "not verified" in decoded.warning

  test "hashes have expected lengths":
    check hashText("md5", "test").value.len == 32
    check hashText("sha256", "test").value.len == 64

suite "service logic":
  test "Windows WiFi fixture parser":
    let fixture = """
SSID 1 : Lab Network
    Authentication         : WPA2-Personal
    BSSID 1                : aa:bb:cc:dd:ee:ff
         Signal            : 82%
         Channel           : 6
"""
    let networks = parseWindowsNetworks(fixture)
    check networks.len == 1
    check networks[0].ssid == "Lab Network"
    check networks[0].channel == 6
    check networks[0].band == wb24Ghz

  test "security header assessment is neutral":
    let findings = assessSecurityHeaders(@[("X-Content-Type-Options", "nosniff")])
    check findings.len == 6
    check findings[2].status == "Present"
    check "not proof" notin findings[0].explanation.toLowerAscii()
    check "bukti kerentanan" in findings[0].explanation

suite "SQLite history":
  test "insert query and clear":
    let dbPath = getTempDir() / ("nim_wifi_test_" & $getTime().toUnix & ".sqlite3")
    let opened = openHistoryStore(dbPath)
    check opened.ok
    if opened.ok:
      let inserted = opened.value.insert(HistoryEntry(category: hcPing, createdAt: now().utc,
        title: "Ping", target: "127.0.0.1", summary: "Reachable"))
      check inserted.ok
      let rows = opened.value.query(category = "ping")
      check rows.ok
      check rows.value.len == 1
      check rows.value[0].target == "127.0.0.1"
      check opened.value.clear(category = "ping").ok
      opened.value.close()
    if fileExists(dbPath): removeFile(dbPath)
    if fileExists(dbPath & "-wal"): removeFile(dbPath & "-wal")
    if fileExists(dbPath & "-shm"): removeFile(dbPath & "-shm")
