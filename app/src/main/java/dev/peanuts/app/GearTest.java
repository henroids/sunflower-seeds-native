package dev.peanuts.app;

import android.content.Context;

import java.io.File;
import java.io.FileWriter;
import java.io.IOException;

/**
 * PEANUTS(sunflower): a test for MLB The Show 26 alone: the step that keeps the pants behind the gear (engine/gfx/vk_android/vka_spvpatch.c
 * vka_spv_gear_push), changed live from the in-game panel's Display tab. Fix A leaves cloth beside the gear's edge alone; Fix B also moves cloth half as
 * far at most. The test app begins each start with Fix A, the official app with Original, the game's own; a switch is a line in the log ("ctl: env DM_VK_GEAR_PUSH=...").
 * It goes once the result is in.
 */
final class GearTest {
    private GearTest() {}

    static final String[] NAMES = {"Fix A", "Fix B", "Original", "Off"};
    private static final int[] PUSH = {1, 3, 0, 2};   // DM_VK_GEAR_PUSH
    private static final boolean TEST_APP = BuildConfig.APPLICATION_ID.endsWith(".sunflowertest");
    private static int at = TEST_APP ? 0 : 2;   // this run's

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
