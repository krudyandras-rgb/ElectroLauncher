# Electro Launcher Windows packaging

Run `build-release.ps1` from an x64 Visual Studio developer PowerShell to build the Windows launcher and then produce both installer packages. The script reads the product version from the workspace manifest and writes generated files under the ignored `build/release` folder.

- `ElectroLauncherSetup.exe` installs Electro Launcher. The default location is `%LOCALAPPDATA%\Programs\ElectroLauncher`; the desktop shortcut is selected by default and a Start menu shortcut is created.
- `ElectroLauncherUpdate.exe` uses the same versioned payload, skips the welcome and folder pages, and updates the existing installation. It is a full replacement package, not a binary-delta patch.
- Both packages use the same Inno Setup AppId. Inno creates and installs its standard uninstaller; the Start menu includes an uninstall shortcut. Uninstalling removes installed application files and shortcuts, while launcher/Minecraft data outside the application folder is left in place.
- The updater can find the previous custom Electro Launcher folder through its `InstallLocation` registry value and removes the old custom uninstaller file and registration during installation.

For each release, update the workspace version and run `build-release.ps1`. It rebuilds the launcher, installer, and updater from the same source and payload.
