fn main() {
    #[cfg(windows)]
    {
        let mut res = winresource::WindowsResource::new();
        res.set_icon("icons/icon.ico");

        let version = env!("CARGO_PKG_VERSION");
        res.set("CompanyName", "Electro Launcher contributors");
        res.set("ProductName", "Electro Launcher");
        res.set("FileDescription", "Electro Launcher");
        res.set("LegalCopyright", "© 2026 Polyfrost Inc. and Electro Launcher contributors");
        res.set("OriginalFilename", "ElectroLauncher.exe");
        res.set("InternalName", "electro_launcher");
        res.set("FileVersion", version);
        res.set("ProductVersion", version);

        res.compile()
            .expect("failed to embed Windows icon resource");
    }
}
