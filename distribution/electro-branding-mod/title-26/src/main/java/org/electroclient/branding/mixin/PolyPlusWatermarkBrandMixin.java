package org.electroclient.branding.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.Pseudo;
import org.spongepowered.asm.mixin.injection.Constant;
import org.spongepowered.asm.mixin.injection.ModifyConstant;

@Pseudo
@Mixin(targets = "org.polyfrost.polyplus.client.gui.ClientWatermark", remap = false)
abstract class PolyPlusWatermarkBrandMixin {
    @ModifyConstant(method = "*", constant = @Constant(stringValue = "assets/polyplus/mainmenu/logo.svg"), require = 0, remap = false)
    private static String electroWatermarkMark(String original) {
        return "assets/electro_branding/mainmenu/logo.svg";
    }

    @ModifyConstant(method = "*", constant = @Constant(stringValue = "assets/polyplus/brand/oneclient.svg"), require = 0, remap = false)
    private static String electroWatermarkWordmark(String original) {
        return "assets/electro_branding/brand/wordmark.svg";
    }
}
