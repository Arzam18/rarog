# Rarog Android ARM64 verification record

## Source audit

- Engine: Rarog 2.8.0, Rust 2024 edition; pinned Rust toolchain from
  `rust-toolchain.toml` (1.100.1).
- Android target: `aarch64-linux-android`, API 24, Android NDK r27c
  27.2.12479018, Bionic.
- Existing `xtask` already defines the portable AArch64 build flags as
  `-C target-cpu=generic` and has an ARM64 ISA verifier. No separate search or
  evaluation implementation was introduced.
- `src/tt.rs` already contains the AArch64 cache-prefetch assembly path.
- `src/physical_memory.rs` and `src/unix.rs` already include Android cfgs.
- Android-specific source fix: do not emit `cargo:rustc-link-lib=pthread` for
  Android because Bionic exposes pthread through `libc`.
- There is no external NNUE network to package; Rarog uses its built-in tuned
  evaluation. Syzygy tablebases remain optional UCI-configured external files.

## CI checks configured

1. Cross-build using `cargo xtask build --target aarch64-linux-android --nopgo`.
2. `xtask` names the Android artifact separately from Linux ARM64.
3. Rarog's `cargo xtask verify-isa` ARM64 contract: require the existing
   prefetch instruction and reject SVE, AES, SHA2 and DotProd instructions.
4. The NDK r27 linker receives both `-z max-page-size=16384` and
   `-z common-page-size=16384` for Android 16 KiB page compatibility.
5. ELF must be AArch64 ELF64 PIE with `/system/bin/linker64` as interpreter.
6. Every `PT_LOAD` segment must have at least 16 KiB alignment. If a
   `GNU_RELRO` segment exists, its end must be 16 KiB aligned or coincide with
   the end of its containing writable `PT_LOAD` segment; absence of `GNU_RELRO`
   is also accepted by Android's 16 KiB compatibility guidance.
7. ELF dynamic dependencies must not include `libpthread` or
   `libc++_shared.so`.

## Verification status

The source and workflow were inspected and prepared in this environment. A
local Rust/NDK toolchain was not available, so no local Android NDK build,
DroidFish launch, or on-device tournament test is claimed. Those checks run
when the GitHub Actions workflow is triggered; device runtime testing remains
necessary after a successful workflow.
