switch("threads", "on")
switch("mm", "orc")
switch("define", "ssl")
switch("path", "src")
switch("warning", "UnusedImport:off")

when defined(windows):
  # Keep Nimble-installed 32-bit compiler shims from accidentally producing a
  # target that cannot link with the project's 64-bit MinGW toolchain.
  switch("cpu", "amd64")

when defined(release):
  switch("opt", "speed")
  switch("define", "strip")
# begin Nimble config (version 2)
--noNimblePath
when withDir(thisDir(), system.fileExists("nimble.paths")):
  include "nimble.paths"
# end Nimble config
