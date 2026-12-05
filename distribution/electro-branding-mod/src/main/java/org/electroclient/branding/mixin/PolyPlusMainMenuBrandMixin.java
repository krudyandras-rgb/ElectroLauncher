package org.electroclient.branding.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.Constant;
import org.spongepowered.asm.mixin.injection.ModifyConstant;

@Mixin(targets = "org.polyfrost.polyplus.client.gui.PolyPlusMainMenuScreenKt", remap = false)
abstract class PolyPlusMainMenuBrandMixin {
    @ModifyConstant(method = "*", constant = @Constant(stringValue = "ONECLIENT"), require = 0, remap = false)
    private static String electroBrandUpper(String original) {
        return "ELECTRO LAUNCHER";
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
