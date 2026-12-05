# Electro Client Branding mod

This original Fabric client mod changes the PolyPlus 2.3+ window title and visible OneClient labels in its onboarding wizard. It is scoped to Minecraft 26.3 and does not edit or redistribute the PolyPlus JAR. Polyfrost's code, services, terms, and attribution remain intact.

The Electro Launcher installs the built JAR into the active mods directory immediately before launching its own Minecraft 26.3 Fabric client instance. It does not auto-install into third-party launchers or unrelated instances.

Build the supported version mods from their source projects with `build-all.ps1`. This uses Java 21 for Minecraft 1.20/1.21 targets, Java 25 for Minecraft 26.3, and Gradle 9.8.2. Generated JARs are local build outputs and are excluded from version control.
