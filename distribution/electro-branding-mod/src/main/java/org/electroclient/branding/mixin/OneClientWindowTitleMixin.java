package org.electroclient.branding.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

@Mixin(targets = "org.polyfrost.polyplus.client.OneClientWindowTitle", remap = false)
abstract class OneClientWindowTitleMixin {
    @Inject(
        method = "apply(Ljava/lang/String;)Ljava/lang/String;",
        at = @At("HEAD"),
        cancellable = true,
        remap = false
    )
    private static void electroBrandTitle(String vanillaTitle, CallbackInfoReturnable<String> result) {
        String gameTitle = vanillaTitle == null ? "Minecraft" : vanillaTitle;
        gameTitle = gameTitle.replaceFirst("(?i)^OneClient\\s*-\\s*", "");
        result.setReturnValue("Electro Client - " + gameTitle);
    }
}
