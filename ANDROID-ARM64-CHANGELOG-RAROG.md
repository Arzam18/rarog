# Rarog Android ARM64 port — upstream 2.9.0-dev

- Carried the Android Bionic build support forward from the 2.8.0 Android
  port onto the newer 2.9.0-dev source without replacing newer engine files.
- Kept the upstream ARM64 `generic` code-generation baseline. This includes
  the mandatory AArch64 NEON baseline and the existing TT `prfm` path.
- Updated `build.rs` so Android does not request a separate `-lpthread`;
  Bionic supplies pthread through libc.
- Updated `xtask` artifact naming so `aarch64-linux-android` outputs use the
  `android` platform tag rather than being mislabeled as Linux.
- Added a regression test for the Android artifact name.
- Added the NDK r27c/API 24 linker wrapper with 16 KiB maximum and common
  page-size settings, plus a manual GitHub Actions build and ELF/ISA checks.
- This project has no external NNUE network to copy. Its Syzygy tablebases
  remain optional external files configured by the user.
- No separate DotProd build is provided: the current Rarog source has no
  dedicated SDOT/UDOT evaluation kernel, and its ARM64 ISA contract rejects
  DotProd instructions. The deliverable is one portable ARM64/NEON binary.
- Android builds are non-PGO because the x86-64 GitHub runner cannot execute
  the ARM64 PGO training binary.
