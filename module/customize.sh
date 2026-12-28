# shellcheck disable=SC2034
# Read by the root manager's install framework, which sources this file —
# not used within customize.sh itself, hence the "unused" false positive.
SKIPUNZIP=1

DATADIR="/data/adb/v2flux"

ui_print "- Detected Architecture: $ARCH"

# ---------------------------------------------------------------------------
# 1. Extract only the matching architecture's binaries.
#    SKIPUNZIP=1 means nothing is extracted unless it is listed here, so this
#    block is the module's complete file manifest.
# ---------------------------------------------------------------------------
mkdir -p "$MODPATH/bin"

case "$ARCH" in
    arm64) ABI=arm64-v8a ;;
    arm)   ABI=armeabi-v7a ;;
    x64)   ABI=x86_64 ;;
    x86)   ABI=x86 ;;
    *)
        ui_print "! Unsupported CPU architecture: $ARCH"
        abort "! This module supports arm64-v8a, armeabi-v7a, x86_64 and x86 only."
        ;;
esac

# This file is shipped in two layouts:
#   * the V2Flux APK (flash it renamed to .zip): executables are the app's
#     native libs, lib/<abi>/lib{xray,v2flux_helper}.so
#   * the headless module zip from build.sh: bin/<abi>/{xray,v2flux_helper}
# (curl is built into v2flux_helper: `v2flux_helper curl ...`)
if unzip -l "$ZIPFILE" 2>/dev/null | grep -q "lib/$ABI/libxray.so"; then
    ui_print "- Extracting Xray-core for $ABI (from APK)..."
    LIBTMP="${TMPDIR:-/data/local/tmp}/mv_lib"
    rm -rf "$LIBTMP"; mkdir -p "$LIBTMP"
    unzip -j -o "$ZIPFILE" "lib/$ABI/libxray.so" "lib/$ABI/libv2flux_helper.so" "lib/$ABI/libbpf2socks.so" \
        -d "$LIBTMP" >&2 || abort "! Failed to extract $ABI binaries"
    mv -f "$LIBTMP/libxray.so"            "$MODPATH/bin/xray"
    mv -f "$LIBTMP/libv2flux_helper.so" "$MODPATH/bin/v2flux_helper"
    mv -f "$LIBTMP/libbpf2socks.so"        "$MODPATH/bin/bpf2socks"
    rm -rf "$LIBTMP"
else
    ui_print "- Extracting Xray-core for $ABI..."
    unzip -j -o "$ZIPFILE" "bin/$ABI/*" -d "$MODPATH/bin" >&2 || abort "! Failed to extract $ABI binaries"
fi

# curl is an applet of the helper: bin/curl -> v2flux_helper (argv[0] picks the applet)
rm -f "$MODPATH/bin/curl"
ln -s v2flux_helper "$MODPATH/bin/curl" || abort "! Failed to create bin/curl symlink"

# ---------------------------------------------------------------------------
# 2. Extract scripts and routing databases. (The Web UI is the V2Flux app.)
#    uninstall.sh MUST be in this list — it was previously omitted, so the
#    root solution never found it and user credentials in $DATADIR survived
#    module removal indefinitely.
# ---------------------------------------------------------------------------
ui_print "- Extracting management scripts..."
unzip -j -o "$ZIPFILE" "service.sh"       -d "$MODPATH" >&2 || abort "! Failed to extract service.sh"
unzip -j -o "$ZIPFILE" "uninstall.sh"     -d "$MODPATH" >&2 || abort "! Failed to extract uninstall.sh"
unzip -j -o "$ZIPFILE" "action.sh"        -d "$MODPATH" >&2 || abort "! Failed to extract action.sh"
unzip -j -o "$ZIPFILE" "bin/geoip.dat"    -d "$MODPATH/bin" >&2 || abort "! Failed to extract geoip.dat"
unzip -j -o "$ZIPFILE" "bin/geosite.dat"  -d "$MODPATH/bin" >&2 || abort "! Failed to extract geosite.dat"
unzip -j -o "$ZIPFILE" "module.prop"      -d "$MODPATH" >&2 || abort "! Failed to extract module.prop"

# ---------------------------------------------------------------------------
# 3. Verify the payload actually landed before we let the install succeed.
#    A half-extracted module used to install "successfully" and then fail
#    silently at boot with no indication of why.
# ---------------------------------------------------------------------------
ui_print "- Verifying payload..."
for f in bin/xray bin/v2flux_helper bin/bpf2socks bin/geoip.dat bin/geosite.dat \
         service.sh uninstall.sh action.sh; do
    [ -s "$MODPATH/$f" ] || abort "! Missing or empty after extraction: $f"
done

# ---------------------------------------------------------------------------
# 4. Permissions.
#    Magisk applies its defaults BEFORE sourcing this script, and with
#    SKIPUNZIP=1 nothing existed at that point — so every mode must be set
#    here explicitly.
# ---------------------------------------------------------------------------
ui_print "- Setting permissions..."
set_perm_recursive "$MODPATH"        0 0 0755 0644
set_perm_recursive "$MODPATH/bin"    0 0 0755 0755
set_perm "$MODPATH/service.sh"       0 0 0755
set_perm "$MODPATH/uninstall.sh"     0 0 0755
set_perm "$MODPATH/action.sh"        0 0 0755
# geo databases are data, not executables
set_perm "$MODPATH/bin/geoip.dat"    0 0 0644
set_perm "$MODPATH/bin/geosite.dat"  0 0 0644

# ---------------------------------------------------------------------------
# 5. Private data directory.
#    Holds profiles, settings and config.json — i.e. every server address,
#    UUID, password and WireGuard private key the user imports. 0700/0600,
#    root-owned. (/data/adb is already 0700, this is defence in depth.)
# ---------------------------------------------------------------------------
ui_print "- Preparing $DATADIR"
[ -e "$DATADIR" ] && [ ! -d "$DATADIR" ] && rm -f "$DATADIR"
mkdir -p "$DATADIR"
# V2Flux is a fork of Magic V2Ray with its own module id/data dir. Migrate the
# old data once (never overwrite existing V2Flux data) and disable the old
# module: both engines share the TUN device and iptables chains, so they must
# not run at the same time.
OLD_DATADIR="/data/adb/magic_v2ray"
if [ -d "$OLD_DATADIR" ] && [ ! -f "$DATADIR/profiles.base64" ]; then
    ui_print "- Migrating data from Magic V2Ray ($OLD_DATADIR)..."
    cp -a "$OLD_DATADIR/." "$DATADIR/" 2>/dev/null || ui_print "! Data migration failed; old data left untouched."
fi
if [ -d "/data/adb/modules/magic_v2ray" ]; then
    touch "/data/adb/modules/magic_v2ray/disable" 2>/dev/null
    ui_print "- Disabled the old magic_v2ray module (same TUN/iptables chains)."
fi
set_perm "$DATADIR" 0 0 0700
for f in profiles.base64 settings.base64 active_config.txt config.json ip_hunt.list; do
    [ -f "$DATADIR/$f" ] && set_perm "$DATADIR/$f" 0 0 0600
done

# ---------------------------------------------------------------------------
# 6. Install the app too, when this zip is the APK itself (v2flux.apk
#    renamed to .zip). Best effort: the module is already installed, and the app
#    also (re)installs/updates it on first launch.
# ---------------------------------------------------------------------------
if unzip -l "$ZIPFILE" 2>/dev/null | grep -q "AndroidManifest.xml"; then
    # Keep a copy of the APK inside the module: action.sh installs the app from
    # it when the app is not installed yet (e.g. after uninstalling the app).
    cp -f "$ZIPFILE" "$MODPATH/app.apk"
    set_perm "$MODPATH/app.apk" 0 0 0644
    if command -v pm >/dev/null 2>&1; then
        ui_print "- Installing the V2Flux app..."
        TMPAPK="/data/local/tmp/v2flux_install.apk"
        if cp -f "$ZIPFILE" "$TMPAPK" && chmod 644 "$TMPAPK"; then
            PMOUT="$(pm install -r "$TMPAPK" 2>&1)"
            case "$PMOUT" in
                *Success*) ui_print "  App installed." ;;
                *) ui_print "! App install failed: $PMOUT"
                   ui_print "  Install the .apk manually (rename back to .apk)." ;;
            esac
        else
            ui_print "! Could not stage the APK for installation."
        fi
        rm -f "$TMPAPK"
    else
        ui_print "! 'pm' not available here (recovery?). Install the .apk manually."
    fi
fi

ui_print " "
ui_print "  V2Flux installed."
ui_print "  Open the V2Flux app to configure."
ui_print " "
