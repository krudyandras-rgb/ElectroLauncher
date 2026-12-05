package org.electroclient.branding.mixin;

import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.Pseudo;
import org.spongepowered.asm.mixin.injection.Constant;
import org.spongepowered.asm.mixin.injection.ModifyConstant;

@Pseudo
@Mixin(targets = "org.polyfrost.polyplus.client.gui.PolyPlusOnboardingScreenKt", remap = false)
abstract class PolyPlusOnboardingBrandMixin {
    @ModifyConstant(method = "*", constant = @Constant(stringValue = "OneClient"), require = 0, remap = false)
    private static String electroBrand(String original) {
        return "Electro Client";
    }

    @ModifyConstant(method = "*", constant = @Constant(stringValue = "ONECLIENT"), require = 0, remap = false)
    private static String electroBrandUpper(String original) {
        return "ELECTRO CLIENT";
    }

    @ModifyConstant(method = "*", constant = @Constant(stringValue = "Use all of OneClient's screens"), require = 0, remap = false)
    private static String electroUseAllScreens(String original) {
        return "Use all of Electro Client's screens";
    }

    @ModifyConstant(method = "*", constant = @Constant(stringValue = "Use none of OneClient's screens"), require = 0, remap = false)
    private static String electroUseNoScreens(String original) {
        return "Use none of Electro Client's screens";
    }

    @ModifyConstant(method = "*", constant = @Constant(stringValue = "Show the OneClient logo in inventories and options screens. You can move, resize or recolor it later in settings."), require = 0, remap = false)
    private static String electroWatermarkDescription(String original) {
        return "Show the Electro Client mark in inventories and options screens. You can move, resize or recolor it later in settings.";
    }

    @ModifyConstant(method = "*", constant = @Constant(stringValue = "That’s all for now, thank you for choosing OneClient! We hope you have a nice experience using it."), require = 0, remap = false)
    private static String electroWelcome(String original) {
        return "That’s all for now, thank you for choosing Electro Client! We hope you have a nice experience using it.";
    }

    @ModifyConstant(method = "*", constant = @Constant(stringValue = "Welcome to OneClient. Agree to the Terms of Service and Privacy Policy to use online features. Declining turns off crash reports, friends, parties, world hosting, featured servers, cosmetics and the Marketplace. You can change this later in Settings."), require = 0, remap = false)
    private static String electroTerms(String original) {
        return "Welcome to Electro Client. Agree to the Terms of Service and Privacy Policy to use online features. Declining turns off crash reports, friends, parties, world hosting, featured servers, cosmetics and the Marketplace. You can change this later in Settings.";
    }
}
