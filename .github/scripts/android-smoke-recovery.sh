#!/usr/bin/env bash
set -euo pipefail
set -x

source .github/scripts/android-private-storage.sh

full_package="com.mobinpda.lab.yadnegar"
full_activity=".MainActivity"
evidence="build/android-smoke-evidence"
sqlite_evidence="$evidence/sqlite"
mkdir -p "$evidence" "$sqlite_evidence"
printf 'status=running\n' > "$evidence/RESULT.txt"

capture_evidence() {
  set +e
  adb logcat -d > "$evidence/logcat.txt" 2>&1
  adb logcat -d -b crash > "$evidence/crash-buffer.txt" 2>&1
  adb shell dumpsys activity activities > "$evidence/activities.txt" 2>&1
  adb shell "find /data/user/0/$full_package -maxdepth 3 -type f \( -name 'timeline.json*' -o -name 'yadnegar.sqlite3*' \) -exec ls -l {} \;" > "$evidence/full-storage-files.txt" 2>&1
  if [[ ! -s "$evidence/screenshot.png" ]]; then
    adb exec-out screencap -p > "$evidence/screenshot.png" 2>/dev/null
  fi
  adb shell am force-stop "$full_package" >/dev/null 2>&1
  for suffix in "" "-wal" "-shm"; do
    remote="/data/user/0/$full_package/files/yadnegar.sqlite3$suffix"
    if adb shell "test -f '$remote'" >/dev/null 2>&1; then
      adb exec-out cat "$remote" > "$sqlite_evidence/yadnegar.sqlite3$suffix" 2>/dev/null
    fi
  done
  if android_private_file_exists "$full_package" "files/timeline.json.bak"; then
    android_read_private_file "$full_package" "files/timeline.json.bak" > "$evidence/legacy-timeline-json.bak" 2>&1
  fi
}

finish() {
  local exit_code=$?
  trap - EXIT
  if [[ "$exit_code" -eq 0 ]]; then
    sed -i 's/^status=running$/status=success/' "$evidence/RESULT.txt"
  else
    sed -i 's/^status=running$/status=failure/' "$evidence/RESULT.txt"
    printf 'exit_code=%s\n' "$exit_code" >> "$evidence/RESULT.txt"
  fi
  capture_evidence
  exit "$exit_code"
}
trap finish EXIT

adb install -r build/smoke-apk/app-full-release.apk
android_enable_root
adb shell pm path "$full_package" | grep -F "$full_package"

# Seed the same v18 fixture used by the repository's migration/recovery tests.
seed="$(cat test/fixtures/timeline_schema_v18_recovery.json)"
printf '%s\n' "$seed" | android_write_private_file "$full_package" "files/timeline.json"
android_read_private_file "$full_package" "files/timeline.json" | grep -F 'ci-smoke-recovery'

adb logcat -c
adb shell am force-stop "$full_package"
adb shell am start -n "$full_package/$full_activity" | tee "$evidence/first-launch.txt"
sleep 15
adb shell pidof "$full_package" | tee "$evidence/first-pid.txt"
adb shell dumpsys activity activities | grep -F "$full_package" > "$evidence/first-activity.txt"
android_private_file_exists "$full_package" "files/yadnegar.sqlite3"
android_read_private_file "$full_package" "files/timeline.json" | grep -F 'ci-smoke-recovery' > "$evidence/legacy-source-preserved.txt"

# Once the one-time import marker is committed, the JSON file is no longer
# an operational store. Move it away and prove the next launch uses SQLite.
adb shell am force-stop "$full_package"
android_move_private_file "$full_package" "files/timeline.json" "files/timeline.json.bak"
android_private_file_exists "$full_package" "files/timeline.json.bak"
if android_private_file_exists "$full_package" "files/timeline.json"; then
  echo "Legacy JSON unexpectedly remained at its operational path." >&2
  exit 1
fi
adb shell "find /data/user/0/$full_package -maxdepth 3 -type f \( -name 'timeline.json*' -o -name 'yadnegar.sqlite3*' \) -exec ls -l {} \;" | tee "$evidence/storage-before-recovery.txt"

adb shell am start -n "$full_package/$full_activity" | tee "$evidence/recovery-launch.txt"
sleep 15
adb shell pidof "$full_package" | tee "$evidence/recovery-pid.txt"
adb shell dumpsys activity activities | grep -F "$full_package" > "$evidence/recovery-activity.txt"
# Capture the app while its Activity is foregrounded. The EXIT trap runs after
# the database is stopped for a consistent SQLite copy, so it must not replace
# this app screenshot with the Android launcher.
adb exec-out screencap -p > "$evidence/screenshot.png"
test -s "$evidence/screenshot.png"
if android_private_file_exists "$full_package" "files/timeline.json"; then
  echo "SQLite restart incorrectly recreated the legacy JSON store." >&2
  exit 1
fi
android_private_file_exists "$full_package" "files/timeline.json.bak"
if android_private_file_exists "$full_package" "files/timeline.json.tmp"; then
  echo "Legacy JSON staging file was not cleaned." >&2
  exit 1
fi
android_private_file_exists "$full_package" "files/yadnegar.sqlite3"

# Stop the app before copying the database and any WAL sidecars. Python's
# SQLite reader then verifies the committed migration marker and imported row.
adb shell am force-stop "$full_package"
for suffix in "" "-wal" "-shm"; do
  remote="/data/user/0/$full_package/files/yadnegar.sqlite3$suffix"
  if adb shell "test -f '$remote'" >/dev/null 2>&1; then
    adb exec-out cat "$remote" > "$sqlite_evidence/yadnegar.sqlite3$suffix"
  fi
done
python3 - "$sqlite_evidence/yadnegar.sqlite3" <<'PY'
import sqlite3
import sys

database_path = sys.argv[1]
connection = sqlite3.connect(database_path)
try:
    integrity = connection.execute("PRAGMA integrity_check").fetchone()[0]
    assert integrity == "ok", f"SQLite integrity_check returned: {integrity}"
    foreign_key_violations = connection.execute("PRAGMA foreign_key_check").fetchall()
    assert not foreign_key_violations, foreign_key_violations
    marker = connection.execute(
        "SELECT value FROM metadata WHERE key = ?",
        ("legacy_json_import_completed",),
    ).fetchone()
    assert marker == ("complete",), f"Unexpected migration marker: {marker}"
    item = connection.execute(
        "SELECT text FROM timeline_items WHERE id = ?",
        ("ci-smoke-1",),
    ).fetchone()
    assert item == ("ci-smoke-recovery",), f"Imported Timeline row missing: {item}"
finally:
    connection.close()
PY

cat > "$evidence/RESULT.txt" <<'RESULT'
status=success
full_release_install=passed
full_release_launch=passed
full_release_recovery=passed
startup=passed
recovery=passed
storage_marker=preserved
sqlite_integrity=passed
foreign_key_check=passed
sqlite_migration_marker=passed
legacy_json_not_reactivated=passed
staging_cleanup=passed
RESULT
