package org.electroclient.branding.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.Constant;
import org.spongepowered.asm.mixin.injection.ModifyConstant;

@Mixin(targets = "org.polyfrost.polyplus.client.gui.MainMenuFxKt", remap = false)
abstract class PolyPlusMainMenuPerformanceMixin {
    // Keep the animated backdrop, but reduce its 44 particles to 12 for lower-end GPUs.
    @ModifyConstant(method = "<clinit>", constant = @Constant(intValue = 44), require = 0, remap = false)
    private static int electroReduceMainMenuParticles(int original) {
        return 12;
    }
}
