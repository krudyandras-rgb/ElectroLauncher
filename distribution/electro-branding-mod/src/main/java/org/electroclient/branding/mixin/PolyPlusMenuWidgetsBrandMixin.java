package org.electroclient.branding.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.Constant;
import org.spongepowered.asm.mixin.injection.ModifyConstant;

@Mixin(targets = "org.polyfrost.polyplus.client.gui.MenuWidgetsKt", remap = false)
abstract class PolyPlusMenuWidgetsBrandMixin {
    @ModifyConstant(method = "*", constant = @Constant(stringValue = "ONECLIENT"), require = 0, remap = false)
    private static String electroMenuBrand(String original) {
        return "ELECTRO LAUNCHER";
    }
}
