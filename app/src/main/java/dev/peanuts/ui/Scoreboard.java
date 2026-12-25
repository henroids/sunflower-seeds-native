package dev.peanuts.ui;

import android.content.Context;
import android.content.res.AssetManager;
import android.graphics.Typeface;
import android.graphics.drawable.Drawable;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.InsetDrawable;
import android.text.TextUtils;
import android.util.SparseArray;
import java.util.HashMap;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;

/**
 * The Sunflower Seeds apps' look, "Scoreboard" (design option C): square panels on near-black, a purple header strip, labels in a pixel font (Silkscreen),
 * numbers in a dot-matrix font (VT323), text in Space Grotesk, mint for the selection and the main button, amber bulbs for the logo and the icons. Only the
 * Sunflower Seeds apps (applicationId …sunflower, …sunflowertest) have it: its colours, fonts and art come from android/app/src/scoreboard (build.gradle),
 * and every hook asks ON first, so every other build keeps the upstream look. The hooks: Ui / PUi round (no corners), face (the text font), section (pixel
 * labels), header (the strip; no badge on Home), the setup cards (the bulb seed), Setting rows (tile: bulb icons), iconButton (button: the gear and the book);
 * PeanutBackgroundView (BulbBoard: the screen as a bulb board, the seeds marching across it); MainActivity (the status row and the labelled gear on Home).
 * The fonts are OFL-1.1 (assets/fonts/*.txt, android/NOTICE.md)
 */
public final class Scoreboard {
    private Scoreboard() {}

    public static final boolean ON = dev.peanuts.app.BuildConfig.APPLICATION_ID.contains(".sunflower");   // the play app (.sunflower) and the test app (.sunflowertest)
    static final int STRIP = 0xFF5A59A6, ON_STRIP = 0xFFF4F2FF, CELL = 0xFF0B0F09, LINE = 0xFF2E3524, LABEL = 0xFF8A937A, MINT = 0xFFBFF2CC, LAVENDER = 0xFFD9D4F5,
            BOARD = 0xFF060805, TEXT = 0xFFE6EEC6, ON_MINT = 0xFF060805;

    private static AssetManager assets;
    private static Typeface pixel, led;
    private static Context app;   // the application (init), for art drawn where no view's context is at hand (PeanutArt)
    private static final SparseArray<Typeface> sans = new SparseArray<>();
    private static final HashMap<String, Integer> ids = new HashMap<>();   // art name → drawable id (0: none), so a page of rows looks each up once

    /** Loads the fonts once (the first screen's onCreate); without them the hooks keep the system font */
    public static void init(Context c) {
        if (!ON || assets != null) return;
        app = c.getApplicationContext();
        assets = app.getAssets();
        try { pixel = Typeface.createFromAsset(assets, "fonts/Silkscreen-Regular.ttf"); led = Typeface.createFromAsset(assets, "fonts/VT323-Regular.ttf"); }
        catch (RuntimeException e) { pixel = led = null; }
    }

    /** The seed in amber bulbs, turned 15 degrees (res/drawable-nodpi/sb_seed.png, the Sunflower Seeds apps' only), or null: the caller's own drawing */
    public static Drawable seed(Context c) { return ON ? drawable(c, "sb_seed") : null; }

    /** The bulb seed for the app's own drawings that have no context (PeanutArt), once init has run; null elsewhere */
    static Drawable seedArt() { return ON && app != null ? drawable(app, "sb_seed") : null; }

    /** A game's tile with no picture (PUi.tile, Ui.tile): the bulb seed on an olive cell in place of the letter on yellow; false on the plain look */
    public static boolean seedTile(TextView t) {
        Drawable d = seedCell(t.getContext());
        if (d == null) return false;
        t.setBackground(d);
        t.setTextColor(android.graphics.Color.TRANSPARENT);   // only hidden, as tileIcon's picture does
        return true;
    }

    /** A game's cover in the in-game menus (GameMenu, GameRows): the same cell behind the picture, so it shows while the game has none; nothing on the plain look */
    public static void seedCover(ImageView cover) {
        Drawable d = seedCell(cover.getContext());
        if (d == null) return;
        cover.setBackground(d);
        cover.setPadding(0, 0, 0, 0);   // the seed's inset is the background's alone: a picture fills the square
    }

    /** The bulb seed on an olive cell, or null on the plain look */
    private static Drawable seedCell(Context c) {
        Drawable s = seed(c);
        if (s == null) return null;
        android.graphics.drawable.GradientDrawable g = new android.graphics.drawable.GradientDrawable();
        g.setColor(CELL);
        g.setStroke(Math.max(1, dp(c, 1)), LINE);
        return new android.graphics.drawable.LayerDrawable(new Drawable[] {g, new android.graphics.drawable.InsetDrawable(s, 0.16f)});
    }

    /** A game's launcher shortcut with no cover yet (Shortcuts.icon, GameShortcuts.letterIcon): the bulb seed on the app icon's board; null on the plain look */
    public static android.graphics.drawable.Icon seedIcon(Context c) {
        Drawable s = seed(c);
        if (s == null) return null;
        int size = 432, in = Math.round(size * 0.27f);   // 108 dp at 4x; the seed inside the 66 dp circle every launcher shape keeps
        android.graphics.Bitmap b = android.graphics.Bitmap.createBitmap(size, size, android.graphics.Bitmap.Config.ARGB_8888);
        android.graphics.Canvas cv = new android.graphics.Canvas(b);
        cv.drawColor(0xFF151A1D);   // res/values/colors.xml sb_icon_background
        s.setBounds(in, in, size - in, size - in);
        s.draw(cv);
        return android.graphics.drawable.Icon.createWithAdaptiveBitmap(b);
    }

    /** The seed for a logo spot (the setup and empty cards): the bulb seed on the scoreboard look, else the drawing res */
    public static void logo(ImageView v, int res) { Drawable d = seed(v.getContext()); if (d != null) v.setImageDrawable(d); else v.setImageResource(res); }

    /** A row's icon in amber bulbs in place of its emoji, or null: the emoji stays. The art is res/drawable-nodpi/sb_ic_<the emoji's code points in hex,
     *  joined by _, without the variation selector FE0F> (🔑 is sb_ic_1f511), found by name */
    private static Drawable icon(Context c, String emoji) {
        if (!ON || emoji == null || emoji.isEmpty()) return null;
        StringBuilder n = new StringBuilder("sb_ic");
        emoji.codePoints().filter(cp -> cp != 0xFE0F).forEach(cp -> n.append('_').append(Integer.toHexString(cp)));
        Drawable d = drawable(c, n.toString());
        return d == null ? null : new InsetDrawable(d, dp(c, 4));
    }

    /** An icon button's art in amber bulbs (res/drawable-nodpi/sb_<its drawable's name>: the Settings gear, the FAQ book), or null: its own stays */
    public static Drawable button(Context c, int res) {
        if (!ON) return null;
        try { return drawable(c, "sb_" + c.getResources().getResourceEntryName(res)); } catch (android.content.res.Resources.NotFoundException e) { return null; }
    }

    /** The scoreboard art by name, or null: looked up by name (the other builds have none of it), once a name */
    private static Drawable drawable(Context c, String name) {
        Integer id;
        synchronized (ids) {
            id = ids.get(name);
            if (id == null) { id = c.getResources().getIdentifier(name, "drawable", c.getPackageName()); ids.put(name, id); }
        }
        return id == 0 ? null : c.getDrawable(id);
    }

    /** Puts a row's bulb icon (icon) on its emoji tile, if it has one */
    public static void tile(TextView tile, String emoji) {
        Drawable d = icon(tile.getContext(), emoji);
        if (d == null) return;
        tile.setText("");
        tile.setForeground(d);
    }

    /** A settings rail entry (Ui.navItem: Picture, Speed, Advanced, Game options, Controls): its bulb icon before the label instead of the emoji in its text, if it has one */
    public static void navIcon(TextView t, String emoji, CharSequence label) {
        Drawable d = icon(t.getContext(), emoji);
        if (d == null) return;
        int s = dp(t.getContext(), 26); d.setBounds(0, 0, s, s);
        t.setText(label); t.setCompoundDrawables(d, null, null, null); t.setCompoundDrawablePadding(dp(t.getContext(), 10));
    }

    /** A shape's corner radius: none on the scoreboard */
    public static float radius(float px) { return ON ? 0 : px; }

    /** Space Grotesk at a weight (300 to 700), or null: the caller's own font */
    public static Typeface face(int weight) {
        if (!ON || assets == null) return null;
        int w = Math.max(300, Math.min(700, weight));
        synchronized (sans) {
            Typeface t = sans.get(w);
            if (t == null) {
                try { t = new Typeface.Builder(assets, "fonts/SpaceGrotesk.ttf").setFontVariationSettings("'wght' " + w).build(); }
                catch (RuntimeException e) { t = null; }
                if (t == null) return null;
                sans.put(w, t);
            }
            return t;
        }
    }

    /** A sans-serif typeface the app made for a text, as Space Grotesk at its weight on the scoreboard look (the caller's own elsewhere, or without the font) */
    public static Typeface font(Typeface t) {
        if (!ON || t == null) return t;
        int w = android.os.Build.VERSION.SDK_INT >= 28 ? t.getWeight() : t.isBold() ? 700 : 400;
        Typeface s = face(w);
        return s != null ? s : t;
    }

    static Typeface pixelFace() { return pixel; }

    /** A label in the pixel font, upper case (section titles, the strip, the cells' labels) */
    public static void pixel(TextView t, float sp) {
        if (pixel == null) return;
        t.setTypeface(pixel);
        t.setAllCaps(true);
        t.setLetterSpacing(0.12f);
        t.setTextSize(sp);
    }

    /** The page header as the purple strip: its row gets the strip, the title the pixel font */
    public static void strip(Context c, LinearLayout header, TextView title) {
        if (!ON) return;
        int p = dp(c, 16);
        header.setBackgroundColor(STRIP);
        header.setPadding(p, dp(c, 6), dp(c, 8), dp(c, 6));
        title.setTextColor(ON_STRIP);
        pixel(title, 20);
    }

    /** The in-game side panel's frame (SidePanel): the board under its rows, the purple strip under its tabs */
    public static void panelFrame(View sheet, View tabs) { if (!ON) return; sheet.setBackgroundColor(0xF0000000 | (BOARD & 0xFFFFFF)); tabs.setBackgroundColor(STRIP); }

    /** One of the panel's tabs (SidePanel.tabBar): the selected one mint with dark text, the others pale on the strip, all in the pixel font */
    public static void panelTab(TextView t, boolean on) { if (!ON) return; t.setTextColor(on ? ON_MINT : ON_STRIP); t.setBackgroundColor(on ? MINT : 0); if (pixel != null) { t.setTypeface(pixel); t.setAllCaps(true); t.setLetterSpacing(0.08f); } }

    /** The panel's focus colour (its frame round the focused row, SidePanel.focusMoved): mint on the scoreboard look, else def */
    public static int focus(int def) { return ON ? MINT : def; }

    /** Home's status row: one cell a value, label above, the value in the dot-matrix font (label, value pairs; a label may hold a line break). The cells share the width,
     *  none narrower than four would be on this screen (up to CELL_CAP): where they do not fit (five on a phone held upright) the row scrolls sideways */
    private static final int CELL_MIN = 96, CELL_CAP = 120;   // dp
    public static View status(Context c, String... pairs) {
        android.widget.HorizontalScrollView scroll = new android.widget.HorizontalScrollView(c);
        scroll.setHorizontalScrollBarEnabled(false); scroll.setFillViewport(true);
        LinearLayout row = new LinearLayout(c);
        row.setOrientation(LinearLayout.HORIZONTAL);
        scroll.addView(row, new android.widget.FrameLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT));
        for (int i = 0; i + 1 < pairs.length; i += 2) {
            LinearLayout cell = new LinearLayout(c);
            cell.setOrientation(LinearLayout.VERTICAL);
            cell.setGravity(Gravity.CENTER);
            GradientDrawable g = new GradientDrawable(); g.setColor(CELL); g.setStroke(dp(c, 2), LINE);
            cell.setBackground(g);
            cell.setPadding(dp(c, 8), dp(c, 14), dp(c, 8), dp(c, 12));
            TextView l = new TextView(c); l.setText(pairs[i]); l.setTextColor(LABEL); l.setGravity(Gravity.CENTER); l.setMaxLines(2); pixel(l, 10);   // every label one size; a long one (CROWD CONTROL) wraps to a second line
            l.setHeight(sp(c, 32));   // room for two label lines in every cell, so all four stay one height
            TextView v = new TextView(c); v.setText(pairs[i + 1]); v.setTextColor(i / 2 % 2 == 0 ? MINT : LAVENDER); v.setGravity(Gravity.CENTER);
            v.setSingleLine(); v.setEllipsize(TextUtils.TruncateAt.END); v.setTextSize(valueSp(pairs[i + 1])); if (led != null) v.setTypeface(led);
            v.setHeight(sp(c, 48));
            cell.addView(l); cell.addView(v);
            cell.setContentDescription(pairs[i].replace('\n', ' ') + ": " + pairs[i + 1]);
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(dp(c, CELL_MIN), LinearLayout.LayoutParams.MATCH_PARENT);
            if (i > 0) lp.setMarginStart(dp(c, 8));
            row.addView(cell, lp);
        }
        scroll.addOnLayoutChangeListener((v, l, t, r, b, ol, ot, or, ob) -> {   // the width known: the cells share it, never under CELL_MIN
            int n = row.getChildCount(), gap = dp(c, 8), W = r - l;
            int four = Math.min((W - gap * 3) / 4, dp(c, CELL_CAP)), w = Math.max(Math.max(dp(c, CELL_MIN), four), (W - gap * (n - 1)) / Math.max(n, 1));
            if (n == 0 || row.getChildAt(0).getLayoutParams().width == w) return;
            for (int k = 0; k < n; k++) row.getChildAt(k).getLayoutParams().width = w;
            row.post(row::requestLayout);
        });
        return scroll;
    }
    /** A cell shown but not to be used (the second screen on a device with one screen): dimmed, no tap */
    public static void dim(View row, int k, boolean dim) { View cell = cells(row).getChildAt(k); cell.setAlpha(dim ? 0.4f : 1f); cell.setEnabled(!dim); cell.setClickable(!dim); }
    private static LinearLayout cells(View row) { return (LinearLayout) (row instanceof android.widget.HorizontalScrollView ? ((ViewGroup) row).getChildAt(0) : row); }

    /** A status cell (index k of status's row) as a button: a tap runs l */
    public static void tap(View row, int k, View.OnClickListener l) {
        View cell = cells(row).getChildAt(k);
        cell.setClickable(true); cell.setFocusable(true); cell.setOnClickListener(l);
        android.util.TypedValue tv = new android.util.TypedValue();
        if (row.getContext().getTheme().resolveAttribute(android.R.attr.selectableItemBackground, tv, true)) cell.setForeground(row.getContext().getDrawable(tv.resourceId));
    }

    /** A status cell's value (index k of status's row) changed in place */
    public static void value(View row, int k, String v) {
        LinearLayout cell = (LinearLayout) cells(row).getChildAt(k);
        TextView t = (TextView) cell.getChildAt(1); t.setText(v); t.setTextSize(valueSp(v));
        cell.setContentDescription(((TextView) cell.getChildAt(0)).getText().toString().replace('\n', ' ') + ": " + v);
    }

    /** A value's size: 34 sp, smaller for one longer than six characters (a test build's 0.2.136 was cut to "0.2.1…") */
    private static float valueSp(String v) { return v == null || v.length() <= 6 ? 34 : v.length() == 7 ? 28 : 24; }
    private static int sp(Context c, float v) { return Math.round(android.util.TypedValue.applyDimension(android.util.TypedValue.COMPLEX_UNIT_SP, v, c.getResources().getDisplayMetrics())); }
    private static int dp(Context c, float v) { return Math.round(v * c.getResources().getDisplayMetrics().density); }
}
