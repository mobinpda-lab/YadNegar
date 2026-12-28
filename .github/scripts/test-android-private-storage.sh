#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/android-private-storage.sh"

# Android's package filter can return a prefix-colliding package first.
# Also simulate adb root's transient "closed" response while adbd restarts.
rooted=0
root_calls=0
adb() {
  case "$1" in
    shell)
      if [[ "$2" == "id" ]]; then
        if [[ "$rooted" -eq 1 ]]; then
          printf '%s\n' 'uid=0(root) gid=0(root) groups=0(root)'
        else
          printf '%s\n' 'uid=2000(shell) gid=2000(shell) groups=2000(shell)'
        fi
      else
        local package="${@: -1}"
        case "$package" in
          com.example.app)
            printf '%s\n' \
              'package:com.example.app.simple uid:10149' \
              'package:com.example.app uid:10148'
            ;;
          com.example.app.simple)
            printf '%s\n' 'package:com.example.app.simple uid:10149'
            ;;
          *)
            return 1
            ;;
        esac
      fi
      ;;
    root)
      root_calls=$((root_calls + 1))
      rooted=1
      # adb may report "closed" although adbd is restarting successfully.
      return 1
      ;;
    wait-for-device)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

full_uid=$(android_app_uid com.example.app)
simple_uid=$(android_app_uid com.example.app.simple)
test "$full_uid" = '10148'
test "$simple_uid" = '10149'
printf 'PASS: exact package UID resolution (full=%s simple=%s)\n' "$full_uid" "$simple_uid"

android_enable_root
test "$rooted" -eq 1
test "$root_calls" -eq 1
printf 'PASS: transient adb root disconnect is recovered and root UID is verified\n'
