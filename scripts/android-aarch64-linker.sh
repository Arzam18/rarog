#!/usr/bin/env bash
# Cross-link Rarog for Android's Bionic runtime, retaining 16 KiB ELF segments.
set -euo pipefail

: "${ANDROID_NDK_HOME:?ANDROID_NDK_HOME must point to the installed Android NDK}"
linker="${ANDROID_NDK_HOME}/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android24-clang"

if [[ ! -x "${linker}" ]]; then
  printf 'error: Android linker not found: %s\n' "${linker}" >&2
  exit 127
fi

exec "${linker}" \
  -Wl,-z,max-page-size=16384 \
  -Wl,-z,common-page-size=16384 \
  "$@"
