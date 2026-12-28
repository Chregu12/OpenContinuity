#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export TABLE="$tmp/table" CALL="$tmp/call"
cat > "$tmp/adb" <<'ADB'
#!/bin/bash
[ "$*" = "devices -l" ] || exit 1
echo '* daemon started successfully'
echo 'List of devices attached'
cat "$TABLE"
ADB
cat > "$tmp/scrcpy" <<'SCR'
#!/bin/bash
printf '%s\n' "$@" > "$CALL"
exit "${STATUS:-0}"
SCR
chmod +x "$tmp/adb" "$tmp/scrcpy"
export PATH="$tmp:/usr/bin:/bin"
bridge=bin/opencontinuity
reject() {
  if "$bridge" "$@" 2>/dev/null || [ -e "$CALL" ]; then exit 1; fi
}
: > "$TABLE"
reject list
printf '001 device product:a model:Galaxy_S23\n1 offline\nB unauthorized\n' > "$TABLE"
[ "$("$bridge" list)" = "$(printf '001\tdevice\tGalaxy_S23\n1\toffline\tunknown\nB\tunauthorized\tunknown')" ]
reject mirror
reject mirror 1
reject mirror B
reject mirror missing
reject mirror '001; echo unsafe'
"$bridge" mirror 001
printf '%s\n' --serial 001 --window-title OpenContinuity | diff - "$CALL"
rm "$CALL"
printf '001 offline\n' > "$TABLE"
reject mirror 001
printf '001 device\n' > "$TABLE"
rc=0
STATUS=9 "$bridge" mirror 001 || rc=$?
[ "$rc" = 9 ]
echo 'Mirror tests passed'
