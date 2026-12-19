# Patches applied during the image build

Each patch applies to the pinned upstream revision `3237c1496bb7566637d2bacf51c67d8c984d4e56`
and is applied only inside the `bootstrap` build stage. The distributed image
starts again from the pristine upstream checkout.

## `notices-keep-locked-versions.patch`

File: `rattle/bootstrap/notices.sh` (upstream's license/notice collector).

Problem: `copy_crate` writes a scratch `Cargo.toml` that requires each crate at
an exact version (`serde_core = "=1.0.229"`) and deletes the lock file before
running `cargo metadata`. crates.io has since yanked `serde_core 1.0.229`, and
Cargo refuses to select a yanked version unless a lock file already names it:

```
error: failed to select a version for the requirement `serde_core = "=1.0.229"`
  version 1.0.229 is yanked
```

Fix: keep a copy of upstream's own `antt/Cargo.lock` (which `locked_crates`
already installs after `cargo fetch --locked`) and put it back next to the
scratch manifest before `cargo metadata`. The exact-version requirement is
unchanged, and `copy_crate` still fails if the unpacked crate isn't exactly
`<name>-<version>`, so the patch can't substitute a different version.

Verified on x86-64 Linux (RunPod, 2026-12-19 UTC) with nightly-2026-08-15:
unpatched `notices.sh` exits 1 with the error above; patched, it exits 0 and
produces `build/notices/README.md` (25 crate rows, including
`| serde_core | 1.0.229 | MIT OR Apache-2.0 |`), `LICENSE-MUSL` and
`LICENSE-LIBUNWIND`.
