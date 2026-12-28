#!/bin/sh
# Host test of the remote WebUI server (auth, CSRF, brute-force lock, whitelists). Needs a JDK only.
set -e
cd "$(dirname "$0")/.."
J=main/java/vn/synxiosvn/v2flux; OUT=$(mktemp -d)
${JAVAC:-javac} -d "$OUT" $J/MiniJson.java $J/RemoteConfig.java $J/RemoteAuth.java $J/RemoteEngine.java $J/RemoteReflect.java $J/RemoteApi.java $J/RemoteProbes.java \
  $J/RemoteWebServer.java $J/RemoteRootEngine.java $J/RemoteWebMain.java test/java/vn/synxiosvn/v2flux/RemoteWebTest.java
java -cp "$OUT" vn.synxiosvn.v2flux.RemoteWebTest
