#!/usr/bin/env bash
set -euo pipefail
set -x

source .github/scripts/android-private-storage.sh

full_package="com.mobinpda.lab.yadnegar"
simple_package="com.mobinpda.lab.yadnegar.simple"
full_activity=".MainActivity"
simple_activity="com.mobinpda.lab.yadnegar.MainActivity"
evidence="build/android-smoke-evidence"
mkdir -p "$evidence"

capture_evidence() {
  set +e
  adb logcat -d > "$evidence/logcat.txt" 2>&1
  adb logcat -d -b crash > "$evidence/crash-buffer.txt" 2>&1
  adb shell dumpsys activity activities > "$evidence/activities.txt" 2>&1
  adb shell "find /data/user/0/$full_package -maxdepth 3 -type f -name 'timeline.json*' -exec ls -l {} \\;" > "$evidence/full-storage-files.txt" 2>&1
  adb shell "find /data/user/0/$simple_package -maxdepth 3 -type f -name 'simple_events.json*' -exec ls -l {} \\;" > "$evidence/simple-storage-files.txt" 2>&1
  android_read_private_file "$full_package" "files/timeline.json" > "$evidence/recovered-timeline.json" 2>&1
  android_read_private_file "$simple_package" "files/simple_events.json" > "$evidence/simple-events.json" 2>&1
  adb exec-out screencap -p > "$evidence/screenshot.png" 2>/dev/null
}
trap capture_evidence EXIT

adb install -r build/smoke-apk/app-full-release.apk
adb install -r build/smoke-apk/app-simple-release.apk
android_enable_root
adb shell pm path "$full_package" | grep -F "$full_package"
adb shell pm path "$simple_package" | grep -F "$simple_package"

# Keep this recovery fixture aligned with JsonFileTimelineRepository.schemaVersion.
# Schema v18 requires the full current item shape; a stale v2 fixture is
# intentionally rejected by the production fail-closed backup validator.
seed='{"schemaVersion":18,"projects":[],"categories":[],"tags":[],"items":[{"id":"ci-smoke-1","type":"note","text":"ci-smoke-recovery","description":null,"subjectType":null,"projectId":null,"categoryId":null,"tagIds":[],"nextActionAt":null,"createdAt":"2026-08-27T00:00:00.000Z","parentId":null,"occurredAt":null,"reminderAt":null,"reminderRecurrence":"none","reminderKind":"standard","medicationName":null,"medicationAmount":null,"medicationUnit":null,"medicationIntervalMs":null,"medicationScheduleMode":null,"medicationScheduleAnchorAt":null,"medicationDailyTimesMinutes":[],"scheduledAt":null,"actualTakenAt":null,"medicationScheduleSourceId":null,"medicationNotificationsEnabled":false,"followUpStatus":"open"}]}'
printf '%s\n' "$seed" | android_write_private_file "$full_package" "files/timeline.json"
android_read_private_file "$full_package" "files/timeline.json" | grep -F 'ci-smoke-recovery'

adb logcat -c
adb shell am force-stop "$full_package"
adb shell am start -W -n "$full_package/$full_activity" | tee "$evidence/first-launch.txt"
sleep 5
adb shell pidof "$full_package" | tee "$evidence/first-pid.txt"
adb shell dumpsys activity activities | grep -F "$full_package" > "$evidence/first-activity.txt"
android_read_private_file "$full_package" "files/timeline.json" | grep -F 'ci-smoke-recovery' > "$evidence/first-storage-marker.txt"

adb shell am force-stop "$full_package"
android_remove_private_file "$full_package" "files/timeline.json.bak"
android_remove_private_file "$full_package" "files/timeline.json.tmp"
android_move_private_file "$full_package" "files/timeline.json" "files/timeline.json.bak"
if android_private_file_exists "$full_package" "files/timeline.json"; then
  echo "Primary storage unexpectedly remained before recovery." >&2
  exit 1
fi
android_private_file_exists "$full_package" "files/timeline.json.bak"
adb shell "find /data/user/0/$full_package -maxdepth 3 -type f -name 'timeline.json*' -exec ls -l {} \\;" | tee "$evidence/storage-before-recovery.txt"

adb shell am start -W -n "$full_package/$full_activity" | tee "$evidence/recovery-launch.txt"
sleep 5
adb shell pidof "$full_package" | tee "$evidence/recovery-pid.txt"
adb shell dumpsys activity activities | grep -F "$full_package" > "$evidence/recovery-activity.txt"
adb shell "find /data/user/0/$full_package -maxdepth 3 -type f -name 'timeline.json*' -exec ls -l {} \\;" | tee "$evidence/storage-after-recovery.txt"
android_private_file_exists "$full_package" "files/timeline.json"
android_read_private_file "$full_package" "files/timeline.json" | grep -F 'ci-smoke-recovery' > "$evidence/recovered-storage-marker.txt"

if android_private_file_exists "$full_package" "files/timeline.json.bak"; then
  echo "Backup staging file was not cleaned after recovery." >&2
  exit 1
fi
if android_private_file_exists "$full_package" "files/timeline.json.tmp"; then
  echo "Temporary staging file was not cleaned after recovery." >&2
  exit 1
fi

adb shell am start -W -n "$simple_package/$simple_activity" | tee "$evidence/simple-launch.txt"
sleep 5
adb shell pidof "$simple_package" | tee "$evidence/simple-pid.txt"
adb shell dumpsys activity activities | grep -F "$simple_package" > "$evidence/simple-activity.txt"

# Validate and exercise the actual Simple UI, JSON persistence, rename/delete, and cold relaunch.
bash -n .github/scripts/android-simple-crud-smoke.sh
bash .github/scripts/android-simple-crud-smoke.sh

simple_seed='{"schemaVersion":1,"events":[]}'
printf '%s\n' "$simple_seed" | android_write_private_file "$simple_package" "files/simple_events.json"
android_private_file_exists "$simple_package" "files/simple_events.json"
if android_private_file_exists "$full_package" "files/simple_events.json"; then
  echo "Simple data leaked into the full-app private directory." >&2
  exit 1
fi
if android_private_file_exists "$simple_package" "files/timeline.json"; then
  echo "Full-app timeline data leaked into the Simple private directory." >&2
  exit 1
fi

adb logcat -d -b crash > "$evidence/crash-buffer-final.txt" 2>&1 || true
if grep -Fq "$full_package" "$evidence/crash-buffer-final.txt" ||
   grep -Fq "$simple_package" "$evidence/crash-buffer-final.txt"; then
  echo "Crash buffer contains a crash for one of the YadNegar apps." >&2
  cat "$evidence/crash-buffer-final.txt" >&2
  exit 1
fi

printf 'full_release_install=passed\nfull_release_launch=passed\nfull_release_recovery=passed\nstartup=passed\nrecovery=passed\nstorage_marker=preserved\nstaging_cleanup=passed\nsimple_release_install=passed\nsimple_release_launch=passed\nsimple_install=passed\nsimple_launch=passed\ndata_isolation=passed\n' | tee "$evidence/RESULT.txt"
