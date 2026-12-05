# Code signing policy

Free code signing provided by SignPath.io, certificate by SignPath Foundation.

Electro Launcher is an unofficial fan-made fork of Polyfrost OneLauncher / OneClient, distributed under GPL-3.0-only. It is not affiliated with or endorsed by Polyfrost, Mojang, or Microsoft. The original source copyright notices and attribution are retained.

## Team roles

- Committers and reviewers: **@krudyandras-rgb**. Contributions from people outside this group require review before merging.
- Signing approver: **4ndraselectric (@krudyandras-rgb)**. Every public release signing request is reviewed and approved manually in SignPath before signing.
- Maintainer contact: **4ndraselectric@gmail.com**.

All repository and SignPath users must enable multi-factor authentication. Release builds are produced by the GitHub-hosted workflow from reviewed source on a version tag. SignPath origin verification must pass for the repository, branch, commit and workflow before a request can be approved. The release approver checks the source changes, workflow, installer inputs, dependency lockfiles, build output and scan results for each request.

## Privacy and security

The launcher does not send information to other networked services unless the user requests or enables the related feature. Microsoft/Xbox is contacted for Microsoft sign-in; Mojang services provide Minecraft metadata and files; Modrinth and CurseForge are contacted when their content search/download features are used; Polyfrost metadata and Poly+ services provide upstream launcher and cosmetic features; Discord presence is optional. Crash reports are enabled by default after consent, are sent to the upstream Sentry endpoint, exclude default personal identifying information, and can be disabled in Settings. CurseForge access requires a key supplied by the user; this fork contains no upstream service key. Users should review each external service's privacy policy and terms.

The Windows installer creates the selected shortcuts and installation files. Its uninstaller removes those application files and shortcuts and leaves separate Minecraft/launcher data in place.

Report a suspected issue with a signed release to the repository's issue tracker, including the release tag and SHA-256. Do not include account tokens, personal files or private signing requests.
