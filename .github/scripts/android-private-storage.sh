#!/usr/bin/env bash
set -euo pipefail

android_enable_root() {
  local identity

  identity=$(adb shell id | tr -d '\r')
  if [[ "$identity" == uid=0* ]]; then
    return 0
  fi

  # adb root restarts adbd. On a freshly booted emulator, the transport can
  # close before the daemon restart completes. Do not treat that transient
  # disconnect as a root failure: reconnect, then verify the effective UID.
  adb root >/dev/null 2>&1 || true
  adb wait-for-device
  identity=$(adb shell id | tr -d '\r')

  if [[ "$identity" != uid=0* ]]; then
    echo "Release-mode emulator smoke requires root access to seed and verify app-private recovery files." >&2
    echo "adb root completed but the emulator shell is still non-root: $identity" >&2
    echo "The installed APK remains a non-debuggable release build; no debuggable flag is enabled." >&2
    return 1
  fi
}

android_app_uid() {
  local package="$1"
  local uid
  # Modern Android package dumps may expose appId instead of userId.
  # The package-manager UID listing is the supported, stable source.
  # The package filter is a prefix match on some Android releases. For
  # com.example.app it may also return com.example.app.simple first.
  # Select the exact package row before extracting its UID.
  uid=$(adb shell cmd package list packages -U "$package" | tr -d '\r' |
    awk -v exact="package:$package" '
      $1 == exact {
        for (i = 2; i <= NF; i++) {
          if ($i ~ /^uid:[0-9]+$/) {
            sub(/^uid:/, "", $i)
            print $i
            exit
          }
        }
      }
    ')
  if [[ -z "$uid" ]]; then
    echo "Could not resolve Android application UID from package manager for $package." >&2
    adb shell dumpsys package "$package" | grep -E 'userId=|appId=' >&2 || true
    return 1
  fi
  printf '%s\n' "$uid"
}

android_write_private_file() {
  local package="$1"
  local relative_path="$2"
  local content uid base target parent
  content="$(cat)"
  uid=$(android_app_uid "$package")
  base="/data/user/0/$package"
  target="$base/$relative_path"
  parent="$base/$(dirname "$relative_path")"
  adb shell "mkdir -p '$parent'"
  adb shell "chown '$uid:$uid' '$parent' && chmod 700 '$parent'"
  printf '%s\n' "$content" | adb shell "cat > '$target'"
  adb shell "chown '$uid:$uid' '$target' && chmod 600 '$target'"
}

android_read_private_file() {
  local package="$1"
  local relative_path="$2"
  adb shell "cat '/data/user/0/$package/$relative_path'"
}

android_remove_private_file() {
  local package="$1"
  local relative_path="$2"
  adb shell "rm -f '/data/user/0/$package/$relative_path'"
}

android_move_private_file() {
  local package="$1"
  local source="$2"
  local destination="$3"
  adb shell "mv '/data/user/0/$package/$source' '/data/user/0/$package/$destination'"
}

android_private_file_exists() {
  local package="$1"
  local relative_path="$2"
  adb shell "test -e '/data/user/0/$package/$relative_path'"
}
