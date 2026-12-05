use crate::LauncherResult;
use oneclient_net::RequestClient;

#[derive(Debug, Clone, PartialEq, Eq, serde::Deserialize)]
pub struct ChangelogEntry {
    pub version: String,
    pub body: String,
}

#[tracing::instrument(level = "debug", skip(net))]
pub async fn fetch_changelog(net: &RequestClient) -> LauncherResult<Vec<ChangelogEntry>> {
    let _ = net;
    Ok(vec![ChangelogEntry {
        version: "0.1.0".to_string(),
        body: "Electro Launcher is a modified build of [Polyfrost OneClient](https://github.com/Polyfrost/OneLauncher), licensed under [GPL-3.0-only](https://github.com/Polyfrost/OneLauncher/blob/1a566f0ad8638dacdceeaee8d0651fc20edcfa9c/LICENSE). This fork changes the launcher name and artwork, uses D: for its data folder when available, and disables upstream self-updates. Its existing online features may still use Polyfrost services. The launcher is unofficial and is not affiliated with Polyfrost, Mojang, or Microsoft.".to_string(),
    }])
}
