# Electro Launcher

Electro Launcher is a Windows-first branded fork of [Polyfrost OneLauncher / OneClient](https://github.com/Polyfrost/OneLauncher), built from upstream commit `1a566f0ad8638dacdceeaee8d0651fc20edcfa9c` (2026-11-21).

It reuses the upstream launcher engine and its existing screens and workflows for Minecraft instances, Microsoft accounts, supported mod loaders, Java runtimes, Modrinth and CurseForge content, imports/exports, game settings, logs, skins, and Poly+ integrations. It includes the existing mod migration tools: copy browser-installed mods, resource packs, and shaders between compatible instances, and carry compatible packages across Minecraft versions when matching builds are available.

Electro-specific changes include an Electro Storm dark theme and optional rain overlay enabled by default, an offline-profile setup path, disabled upstream self-updates, a Polyfrost attribution in setup, quiet notifications for the special owner conversation, a leave action on direct and group chats, and hiding Pride-named cosmetics from the wardrobe. Offline profiles use local names and UUIDs and do not authenticate with Microsoft; users can add Microsoft sign-in later from Accounts. Cosmetic cards use the 3D player model renderer to preview catalog items on the signed-in player's skin where the service provides a compatible asset. The special conversation remains accessible in chat history; hiding a cosmetic does not change the Poly+ account's stored ownership or equipped data. Upstream code and notices are preserved; this modified work is GPL-3.0-only. See `LICENSE`, `ATTRIBUTION.md`, and `UPSTREAM-README.md`.

## Build on Windows

Use Windows 10/11 x64, Rust 1.100.0, Visual Studio Build Tools with the C++ workload and Windows SDK, Java 17, 21 and 25, Gradle 9.8.2, and an internet connection. From an x64 Visual Studio developer PowerShell, run:

```powershell
.\distribution\electro-branding\build-windows.ps1
```

The optimized executable and installer are written under the ignored `build/release` folder. Build caches are kept under the checkout so they remain on the same drive. The executable uses an optimized profile without full LTO to keep peak build memory reasonable. `distribution/electro-branding/generate-icons.ps1` regenerates the Windows and PNG icons. Electro’s Minecraft branding JARs are generated from their Java source before the launcher build; generated JARs are not committed.

The app stores settings, account data, instances, game files, Java runtimes and caches in the platform’s per-user data folder. Set `ELECTRO_LAUNCHER_DATA_DIR` before launch to choose another folder. The in-app storage settings can also move the data folder.

## Integrations and limits

The launcher still calls the upstream Polyfrost metadata, translation, and Poly+ services for features that depend on them. It does not create a separate cape service or Fabric cape mod. Poly+ capes are the upstream service's feature and require its account/service. Electro Launcher update checks are disabled so the upstream signing key cannot replace this branded fork with an upstream build; a separate signed updater needs an Electro-owned release endpoint and key.

CurseForge API requests require a user-provided CurseForge API key in Settings; this fork does not include upstream credentials. Crash reporting is enabled by default after consent and can be disabled in Settings; reports are sent to the upstream Sentry endpoint and exclude default PII. The launcher connects to Microsoft/Xbox for sign-in, Mojang for game files, Modrinth and CurseForge for content when requested, and Polyfrost metadata/Poly+ services for upstream features. Discord presence is optional. Review each service’s own privacy terms before use.

This is an unofficial fan-made fork and is not affiliated with Polyfrost, Mojang or Microsoft. Microsoft sign-in requires a valid Microsoft account with Minecraft: Java Edition entitlement. Minecraft itself is downloaded from Mojang. **Code signing policy:** see [CODE_SIGNING_POLICY.md](CODE_SIGNING_POLICY.md).
