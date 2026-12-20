#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/android-private-storage.sh"

# Android's package filter can return a prefix-colliding package first.
adb() {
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
}

full_uid=$(android_app_uid com.example.app)
simple_uid=$(android_app_uid com.example.app.simple)

test "$full_uid" = '10148'
test "$simple_uid" = '10149'
printf 'PASS: exact package UID resolution (full=%s simple=%s)\n' "$full_uid" "$simple_uid"
