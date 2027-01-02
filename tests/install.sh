#!/bin/bash
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export LIBIMOBILEDEVICE_DIR="$tmp" LOG="$tmp/log"
cp dist/install-ipa-deb.ts "$tmp/"
cd "$tmp"
printf ipa >AirWeb7.ipa
printf deb >com.local.airweb7_1.0.0_iphoneos-arm.deb
for tool in idevice_id ideviceinstaller iproxy ssh; do
  cat >"$tool" <<'MOCK'
#!/bin/sh
set -eu
case "${0##*/}" in
idevice_id) echo "${IDS-testdevice}";;
ideviceinstaller)
  test "$2" = testdevice && test "$(cat "$4")" = ipa || exit 1
  echo ipa >>"$LOG"
  echo "${ACK-Install: Complete}";;
iproxy) test "$3" = testdevice; echo proxy >>"$LOG"; exec sleep 8;;
ssh)
  test "$(cat)" = deb
  case "$*" in *'dpkg -i'*com.local.airweb7*com.airweb7.daemon*) echo deb >>"$LOG";; *) exit 2;; esac
  exit "${SSH_EXIT-0}";;
esac
MOCK
  chmod +x "$tool"
done
check() {
  : >"$LOG"
  node install-ipa-deb.ts "$1"
  test "$(xargs <"$LOG")" = "$2"
}
check ipa ipa
check deb 'proxy deb'
check both 'ipa proxy deb'
: >"$LOG"
if IDS='a b' node install-ipa-deb.ts; then exit 1; fi
test ! -s "$LOG"
if ACK=failed node install-ipa-deb.ts; then exit 1; fi
test "$(cat "$LOG")" = ipa
if SSH_EXIT=1 node install-ipa-deb.ts deb; then exit 1; fi
rm *.deb
: >"$LOG"
if node install-ipa-deb.ts; then exit 1; fi
test ! -s "$LOG"
