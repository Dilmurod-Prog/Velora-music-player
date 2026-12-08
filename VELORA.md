# Velora

Velora is a private, local-only music player derived from the public Sonora 0.48.0 source.
It keeps Sonora's native GPUI interface and local-library engine while removing the account-first
experience from the application that is built here.

## What changed

- The app opens directly into Local Music and never shows a sign-in screen.
- No Spotify, Apple Music, YouTube Music, Subsonic, Deezer or TIDAL provider is constructed.
- Only embedded and sidecar local lyrics are enabled.
- Automatic update checks are disabled.
- Online integrations are removed from the visible settings and navigation.
- Settings, databases, caches, logs and single-instance identifiers live under `velora`, separate
  from an installed copy of Sonora.
- The executable, window, installer metadata and CLI are named Velora.
- A distinct dark-and-mint Velora icon replaces the original application icon.

The streaming provider implementations remain in the upstream-derived source tree so the change
stays reviewable, but this binary does not instantiate or expose them.

## Windows build

Install the Rust toolchain selected by `rust-toolchain.toml` and the Microsoft C++ build tools,
then run from the repository root:

```powershell
cargo build --release --locked --package velora
```

The portable application is written to `target\release\velora.exe`.

## License and attribution

Velora remains licensed under GPL-3.0-or-later. The original `COPYING`, source notices and Sonora
Contributors attribution are intentionally preserved. This private fork is not endorsed by the
Sonora project.
