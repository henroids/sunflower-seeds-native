package dev.peanuts.app;

import android.content.Context;

import java.io.File;
import java.io.FileWriter;
import java.io.IOException;

/**
 * PEANUTS(sunflower): a test for MLB The Show 26 alone: the step that keeps the pants behind the gear (engine/gfx/vk_android/vka_spvpatch.c
 * vka_spv_gear_push), changed live from the in-game panel's Display tab. Fix A leaves cloth beside the gear's edge alone; Fix B also moves cloth half as
 * far at most. Each start begins
 * with Off, the step left out: no spike, and a little jersey through the chest protector's trim when the catcher leans; a switch is a line in the log ("ctl: env DM_VK_GEAR_PUSH=...").
 * It goes once the result is in.
 */
final class GearTest {
    private GearTest() {}

    static final String[] NAMES = {"Off", "Fix A", "Fix B", "Original"};
    private static final int[] PUSH = {2, 1, 3, 0};   // DM_VK_GEAR_PUSH
    private static int at;   // this run's

    static boolean offered(String titleId) { return dev.peanuts.ui.Scoreboard.ON && Prefs.crowdGame(titleId); }
    static int at() { return at; }
    /** The line a run starts with */
    static String line() { return "DM_VK_GEAR_PUSH=" + PUSH[at]; }

    static void set(Context c, int i) {
        at = i;
        File ext = c.getExternalFilesDir(null);   // GameActivity's DM_CTL: <app files>/ctl.txt
        if (ext == null) return;
        try (FileWriter w = new FileWriter(new File(ext, "ctl.txt"), true)) {
            w.write("env " + line() + "\n");
        } catch (IOException e) { Native.note("[RED] Pants under gear: the choice could not be sent to the game (" + e.getMessage() + ")"); }
    }
}
