package org.electroclient.title.mixin;

import com.mojang.blaze3d.platform.Window;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.ModifyVariable;

@Mixin(Window.class)
abstract class MinecraftTitleMixin {
    @ModifyVariable(method = "setTitle", at = @At("HEAD"), argsOnly = true, ordinal = 0, require = 0)
    private String electro$setWindowTitle(String ignored) {
        return "Electro Launcher 26.3";
    }
}
