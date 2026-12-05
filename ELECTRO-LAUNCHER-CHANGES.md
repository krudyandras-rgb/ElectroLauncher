# Electro Launcher modification notice

This is a modified version of Polyfrost OneLauncher / OneClient, based on upstream commit `1a566f0ad8638dacdceeaee8d0651fc20edcfa9c` from 2026-11-21. Changes include Electro Launcher product/window identity, custom logo and Windows icon, an Electro Launcher data folder on D: by default when available, and disabling upstream self-updates. Existing upstream copyright, third-party notices, and licensing files are retained.

The whole modified launcher remains licensed under GNU GPL version 3 only. The complete source is this repository; the full license text is in `LICENSE`. This build is unofficial and is not affiliated with Polyfrost, Mojang, or Microsoft.

The Electro Client Branding Fabric add-on is original code. The launcher installs it into its own Minecraft 26.3 Fabric profile immediately before launch when PolyPlus is present. It changes the in-game title, the PolyPlus onboarding labels, and the referenced logo asset without modifying or redistributing the PolyPlus JAR. See `distribution/electro-branding-mod/` for sources and build instructions.
