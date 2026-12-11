# Rarog Android ARM64 port

- Added a manual GitHub Actions workflow for the Android Bionic target
  `aarch64-linux-android`, using NDK r27c (27.2.12479018) and API 24.
- Uses Rarog's existing portable `arm64` target configuration
  (`-C target-cpu=generic`), which keeps the artifact on the baseline AArch64
  instruction set with mandatory NEON support.
- Updated `xtask` artifact naming so `aarch64-linux-android` assets are
  named `android`, not `linux`.
- Added an Android linker wrapper that requests both 16 KiB maximum and
  common ELF page sizes (the required NDK r27 configuration for 16 KiB devices).
- Updated `build.rs` not to link `-lpthread` for Android. Bionic supplies
  pthread through `libc`; the Android NDK has no separate `libpthread` library.
- Added post-build ISA checks and ELF checks for AArch64 PIE, the Bionic
  `/system/bin/linker64` interpreter, 16 KiB `PT_LOAD` alignment, Android's
  `GNU_RELRO` alignment rules when a RELRO segment exists, and absence of
  `libpthread` / `libc++_shared.so` dependencies.
- No DotProd variant is produced: this source has no dedicated SDOT/UDOT
  evaluation kernel. The build retains the generic ARM64 feature contract and
  rejects DotProd, AES, SHA2 and SVE instructions.
- Cross-builds are non-PGO because the x86-64 GitHub runner cannot execute the
  Android ARM64 PGO training binary.
