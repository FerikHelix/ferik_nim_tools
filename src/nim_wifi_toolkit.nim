import std/[logging, os]
import uing
import nim_wifi_toolkit/app/[paths, settings]
import nim_wifi_toolkit/storage/history_store
import nim_wifi_toolkit/ui/main_window

proc main() =
  let paths = resolveAppPaths()
  let settings = loadSettings(paths)
  let database = openHistoryStore(paths.databasePath)
  let history = if database.ok: database.value else: nil
  uing.init()
  let app = buildMainWindow(paths, settings, history)
  if getEnv("NIM_WIFI_TOOLKIT_SMOKE_TEST") == "1": app.runNavigationSmokeTest()
  else: app.run()

when isMainModule:
  main()
