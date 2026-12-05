package org.electroclient.branding.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.Pseudo;
import org.spongepowered.asm.mixin.injection.Constant;
import org.spongepowered.asm.mixin.injection.ModifyConstant;

@Pseudo
@Mixin(targets = {"org.polyfrost.polyplus.client.gui.PolyPlusMainMenuScreenKt", "org.polyfrost.polyplus.client.gui.lobbyshell.LobbyChromeKt"}, remap = false)
abstract class PolyPlusMainMenuBrandMixin {
    @ModifyConstant(method = "*", constant = @Constant(stringValue = "ONECLIENT"), require = 0, remap = false)
    private static String electroBrandUpper(String original) {
        return "ELECTRO LAUNCHER";
    }

    @ModifyConstant(method = "*", constant = @Constant(stringValue = "Switch to OneClient v1 main menu"), require = 0, remap = false)
    private static String electroSwitchV1(String original) {
        return "Switch to Electro Launcher v1 main menu";
    }

    @ModifyConstant(method = "*", constant = @Constant(stringValue = "assets/polyplus/mainmenu/logo.svg"), require = 0, remap = false)
    private static String electroMainMenuLogo(String original) {
        return "assets/electro_branding/mainmenu/logo.svg";
    }

    @ModifyConstant(method = "*", constant = @Constant(stringValue = "assets/polyplus/mainmenu/footer-logo.svg"), require = 0, remap = false)
    private static String electroMainMenuFooterLogo(String original) {
        return "assets/electro_branding/mainmenu/footer-logo.svg";
    }
}
