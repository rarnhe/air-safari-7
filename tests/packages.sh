#!/bin/bash
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
unzip -q dist/AirWeb7.ipa -d "$tmp/ipa"
dpkg-deb -R dist/com.local.airweb7_1.0.0_iphoneos-arm.deb "$tmp/deb"
app="$tmp/ipa/Payload/AirWeb7.app"
deb="$tmp/deb"
for path in src/Info.plist Resources/*; do
  cmp "$path" "$app/${path##*/}"
  cmp "$path" "$deb/Applications/AirWeb7.app/${path##*/}"
done
cmp "$app/AirWeb7" "$deb/Applications/AirWeb7.app/AirWeb7"
cmp "$app/daemon/airweb7d" "$deb/usr/local/bin/airweb7d"
cmp "$app/daemon/AirWebTweak.dylib" "$deb/Library/MobileSubstrate/DynamicLibraries/AirWebTweak.dylib"
cmp src/tls/cacert.pem "$deb/var/mobile/Library/AirWeb7/cacert.pem"
cmp src/daemon/LaunchDaemon.plist "$deb/Library/LaunchDaemons/com.airweb7.daemon.plist"
cmp src/tweak/TweakFilter.plist "$deb/Library/MobileSubstrate/DynamicLibraries/AirWebTweak.plist"
sh -n "$deb/DEBIAN/postinst"
sh -n "$deb/DEBIAN/prerm"
tool="${THEOS:-$HOME/theos}/toolchain/linux/iphone"
export LD_LIBRARY_PATH="$HOME/.local/lib:$tool/lib:${LD_LIBRARY_PATH:-}"
libs=$("$tool/bin/otool" -L "$app/daemon/airweb7d")
[[ "$libs" != *UIKit* && "$libs" != *JavaScriptCore* ]]
symbols=$("$tool/bin/nm" -u "$app/AirWeb7" "$app/daemon/airweb7d" "$app/daemon/AirWebTweak.dylib")
if grep -E '_getentropy|_getrandom|_clock_gettime|___cxa_guard' <<<"$symbols"; then exit 1; fi
echo 'AirWeb7 package verification passed.'
