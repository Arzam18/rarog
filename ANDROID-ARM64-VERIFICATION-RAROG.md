# Rarog Android ARM64 verification record — upstream 2.9.0-dev

## Source audit

- New-source foundation: Rarog 2.9.0-dev, Rust 2024 edition, pinned Rust
  toolchain 1.100.1.
- Android target: `aarch64-linux-android`, API 24, Android NDK r27c
  (27.2.12479018), Bionic.
- The newer source already supports Android in `src/lib.rs`, `src/unix.rs`,
  and `src/physical_memory.rs`; no copies of older board, evaluation, or search
  implementations were brought forward.
- The newer source already has a generic AArch64 build target, an ARM64 ISA
  verifier, and the TT `prfm` cache-prefetch path.
- Android-specific source fixes: skip `-lpthread` on Android and ensure
  `xtask` names Android artifacts with the `android` platform tag.
- No external NNUE network is used by Rarog. Syzygy tablebases remain optional.
- Only the generic ARM64/NEON artifact is built. The upstream ARM64 ISA
  contract rejects DotProd (`SDOT`/`UDOT`) and requires the TT prefetch path.

## CI checks configured

1. Cross-build with `cargo xtask build --target aarch64-linux-android --nopgo`.
2. Verify the AArch64 instruction-set contract using
   `cargo xtask verify-isa --target aarch64-linux-android --exe <binary>`.
   The contract requires the existing `prfm` path and rejects SVE, AES, SHA2,
   and DotProd instructions.
3. Link through the NDK r27c clang wrapper with 16 KiB maximum and common
   ELF page sizes.
4. Require ELF64, AArch64, PIE (`ET_DYN`), and `/system/bin/linker64`.
5. Require every `PT_LOAD` alignment to be at least 16 KiB. If a `GNU_RELRO`
   segment exists, require its end to be 16 KiB aligned or coincide with the
   end of its containing writable `PT_LOAD`; absence is accepted.
6. Reject separate `libpthread` and `libc++_shared.so` dependencies.
7. Package the executable and SHA-256 checksum as a workflow artifact.

## Verification status in this workspace

Source-level checks, workflow YAML parsing, shell syntax validation, ZIP
integrity, and patch applicability are performed before delivery. This
workspace does not have the pinned Rust toolchain or Android NDK installed, so
no local Cargo/NDK build or device runtime test is claimed. The Android
workflow performs the cross-build and binary checks when dispatched; device
launch and tournament testing remain necessary after CI succeeds.
