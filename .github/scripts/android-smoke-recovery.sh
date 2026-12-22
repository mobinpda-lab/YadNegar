#!/usr/bin/env bash
set -euo pipefail
set -x

source .github/scripts/android-private-storage.sh

full_package="com.mobinpda.lab.yadnegar"
full_activity=".MainActivity"
evidence="build/android-smoke-evidence"
mkdir -p "$evidence"

capture_evidence() {
  set +e
  adb logcat -d > "$evidence/logcat.txt" 2>&1
  adb logcat -d -b crash > "$evidence/crash-buffer.txt" 2>&1
  adb shell dumpsys activity activities > "$evidence/activities.txt" 2>&1
  adb shell "find /data/user/0/$full_package -maxdepth 3 -type f -name 'timeline.json*' -exec ls -l {} \\;" > "$evidence/full-storage-files.txt" 2>&1
  android_read_private_file "$full_package" "files/timeline.json" > "$evidence/recovered-timeline.json" 2>&1
  adb exec-out screencap -p > "$evidence/screenshot.png" 2>/dev/null
}
trap capture_evidence EXIT

adb install -r build/smoke-apk/app-full-release.apk
android_enable_root
adb shell pm path "$full_package" | grep -F "$full_package"

# Use the same canonical v18 fixture exercised by the repository's Dart recovery test.
seed="$(cat test/fixtures/timeline_schema_v18_recovery.json)"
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

printf 'full_release_install=passed\nfull_release_launch=passed\nfull_release_recovery=passed\nstartup=passed\nrecovery=passed\nstorage_marker=preserved\nstaging_cleanup=passed\n' | tee "$evidence/RESULT.txt"
