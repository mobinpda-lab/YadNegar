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
  adb shell "find /data/user/0/$full_package -maxdepth 3 -type f -name 'yadnegar.sqlite3*' -exec ls -l {} \\;" > "$evidence/sqlite-storage-files.txt" 2>&1
  adb shell am force-stop "$full_package" >/dev/null 2>&1
  for suffix in "" "-wal" "-shm"; do
    remote="/data/user/0/$full_package/files/yadnegar.sqlite3$suffix"
    if adb shell "test -f '$remote'" >/dev/null 2>&1; then
      adb exec-out cat "$remote" > "$sqlite_evidence/yadnegar.sqlite3$suffix" 2>/dev/null
    fi
  done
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

# SQLite is initialized directly. No JSON seed, import, or migration fixture exists.
adb logcat -c
adb shell am force-stop "$full_package"
adb shell am start -n "$full_package/$full_activity" | tee "$evidence/first-launch.txt"
sleep 15
adb shell pidof "$full_package" | tee "$evidence/first-pid.txt"
adb shell dumpsys activity activities | grep -F "$full_package" > "$evidence/first-activity.txt"
android_private_file_exists "$full_package" "files/yadnegar.sqlite3"
if android_private_file_exists "$full_package" "files/timeline.json"; then
  echo "JSON storage path was unexpectedly created." >&2
  exit 1
fi

# Restart must reopen the same SQLite database without creating JSON storage.
adb shell am force-stop "$full_package"
adb shell am start -n "$full_package/$full_activity" | tee "$evidence/recovery-launch.txt"
sleep 15
adb shell pidof "$full_package" | tee "$evidence/recovery-pid.txt"
adb shell dumpsys activity activities | grep -F "$full_package" > "$evidence/recovery-activity.txt"
# Capture the installed application while it is foregrounded, before stopping it for SQLite inspection.
adb exec-out screencap -p > "$evidence/screenshot.png"
python3 - "$evidence/screenshot.png" <<'PY'
import pathlib
import sys

screenshot = pathlib.Path(sys.argv[1]).read_bytes()
assert screenshot.startswith(bytes.fromhex("89504e470d0a1a0a")), "Invalid Android screenshot"
assert len(screenshot) > 10000, "Android screenshot is unexpectedly small"
PY
android_private_file_exists "$full_package" "files/yadnegar.sqlite3"
if android_private_file_exists "$full_package" "files/timeline.json"; then
  echo "SQLite restart unexpectedly created a JSON storage file." >&2
  exit 1
fi

# Stop the app before copying SQLite and any WAL sidecars for independent checks.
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
    version = connection.execute("PRAGMA user_version").fetchone()[0]
    assert version == 12, f"Unexpected SQLite schema version: {version}"
    tables = {
        row[0]
        for row in connection.execute(
            "SELECT name FROM sqlite_master WHERE type = 'table'"
        )
    }
    required = {
        "timeline_items",
        "projects",
        "categories",
        "tags",
        "timeline_item_tags",
        "medication_daily_times",
        "timeline_checklist_items",
        "timeline_subject_occurrences",
    }
    assert required.issubset(tables), f"Missing SQLite tables: {required - tables}"
    assert "metadata" not in tables, "Obsolete JSON migration metadata table remains"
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
sqlite_integrity=passed
foreign_key_check=passed
sqlite_schema_version=12
sqlite_tables=passed
sqlite_subject_occurrences=passed
installed_app_screenshot=passed
no_json_storage_path=passed
no_json_migration_metadata_table=passed
RESULT
