#!/bin/bash
set -e

APP_DIR="$HOME/anx-jet"
PKG="com/anx/jetkeyboard"
mkdir -p "$APP_DIR/src/$PKG" "$APP_DIR/res/xml" "$APP_DIR/res/layout" "$APP_DIR/res/values" "$APP_DIR/build"

if [ ! -f "$APP_DIR/android.jar" ]; then
    echo "[!] android.jar nahi mila!"
    exit 1
fi

echo "[1/6] Creating AndroidManifest.xml..."
cat > "$APP_DIR/AndroidManifest.xml" << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.anx.jetkeyboard"
    android:versionCode="3"
    android:versionName="3.0 ULTRA GLOW">

    <uses-sdk android:minSdkVersion="21" android:targetSdkVersion="34" />
    <uses-permission android:name="android.permission.VIBRATE" />

    <application android:label="ANX JET KEYBOARD">
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:theme="@android:style/Theme.DeviceDefault.NoActionBar">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>

        <service
            android:name=".AnxJetIME"
            android:exported="true"
            android:label="ANX JET KEYBOARD"
            android:permission="android.permission.BIND_INPUT_METHOD">
            <intent-filter>
                <action android:name="android.view.InputMethod" />
            </intent-filter>
            <meta-data
                android:name="android.view.im"
                android:resource="@xml/method" />
        </service>
    </application>
</manifest>
EOF

echo "[2/6] Creating XML resources..."
cat > "$APP_DIR/res/xml/method.xml" << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<input-method xmlns:android="http://schemas.android.com/apk/res/android"
    android:settingsActivity="com.anx.jetkeyboard.MainActivity">
    <subtype
        android:label="ANX JET v3.0 (Neon Glow)"
        android:imeSubtypeLocale="en_US"
        android:imeSubtypeMode="keyboard" />
</input-method>
EOF

cat > "$APP_DIR/res/values/strings.xml" << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">ANX JET KEYBOARD</string>
</resources>
EOF

echo "[3/6] Creating MainActivity.java..."
cat > "$APP_DIR/src/$PKG/MainActivity.java" << 'EOF'
package com.anx.jetkeyboard;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.os.Bundle;
import android.provider.Settings;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.view.inputmethod.InputMethodManager;
import android.widget.*;
import org.json.JSONArray;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public class MainActivity extends Activity {

    private static final String PREFS = "AnxJetPrefsV3";
    private static final String KEY_WORDS = "saved_words";
    public static final String KEY_VIB = "vibrate_on";
    private List<String> wordsList;
    private ArrayAdapter<String> adapter;

    public static final List<String> DEFAULT_WORDS = Arrays.asList(
        "HELLO", "HI BRO", "OKAY", "THANKS", "WAIT", "COMING", "DONE", "GG",
        "OP", "PRO", "NOOB", "RUSH", "REVIVE", "HELP", "ONE TAP", "HEADSHOT",
        "LOL", "BRB", "GM", "GN", "YES", "NO", "SURE", "BUSY", "CALL ME",
        "ON MY WAY", "WHERE ARE YOU", "SEND LINK", "NICE", "AWESOME", "FIRE",
        "READY", "START", "STOP", "BACK", "SORRY", "LOVE", "BRO", "SIR",
        "CHECK", "UPDATE", "FIXED", "WORKING", "FAST", "ZERO LAG", "ANX JET",
        "SUBSCRIBE", "LIKE", "SHARE", "COMMENT", "DISCORD", "TELEGRAM", "UPI"
    );

    public static List<String> loadWords(Context ctx) {
        SharedPreferences prefs = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        String json = prefs.getString(KEY_WORDS, null);
        List<String> list = new ArrayList<>();
        if (json != null) {
            try {
                JSONArray arr = new JSONArray(json);
                for (int i = 0; i < arr.length(); i++) list.add(arr.getString(i));
                return list;
            } catch (Exception ignored) {}
        }
        return new ArrayList<>(DEFAULT_WORDS);
    }

    public static void saveWords(Context ctx, List<String> list) {
        SharedPreferences prefs = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        prefs.edit().putString(KEY_WORDS, new JSONArray(list).toString()).apply();
    }

    private GradientDrawable roundGrad(String c1, String c2, float r, String stroke, int sw) {
        GradientDrawable gd = new GradientDrawable(
            GradientDrawable.Orientation.TL_BR,
            new int[]{Color.parseColor(c1), Color.parseColor(c2)}
        );
        gd.setCornerRadius(r);
        if (stroke != null) gd.setStroke(sw, Color.parseColor(stroke));
        return gd;
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setBackground(roundGrad("#04060D", "#0B1021", 0f, null, 0));
        root.setPadding(36, 56, 36, 32);

        // Glowing Header Card
        LinearLayout header = new LinearLayout(this);
        header.setOrientation(LinearLayout.VERTICAL);
        header.setPadding(38, 36, 38, 36);
        header.setBackground(roundGrad("#0B132B", "#1C0B36", 38f, "#00F0FF", 3));
        root.addView(header);

        TextView title = new TextView(this);
        title.setText("⚡ ANX JET KEYBOARD");
        title.setTextColor(Color.parseColor("#E0F2FE"));
        title.setTextSize(24);
        title.setTypeface(Typeface.DEFAULT_BOLD);
        title.setShadowLayer(18f, 0f, 0f, Color.parseColor("#00F0FF"));
        header.addView(title);

        TextView sub = new TextView(this);
        sub.setText("v3.0 ULTRA GLOW • 3D Neon Keys • Zero Lag");
        sub.setTextColor(Color.parseColor("#38BDF8"));
        sub.setTextSize(13);
        sub.setPadding(0, 8, 0, 0);
        sub.setShadowLayer(10f, 0f, 0f, Color.parseColor("#00F0FF"));
        header.addView(sub);

        Button btnEnable = new Button(this);
        btnEnable.setText("1. ENABLE KEYBOARD (SETTINGS)");
        btnEnable.setTextColor(Color.parseColor("#030712"));
        btnEnable.setTypeface(Typeface.DEFAULT_BOLD);
        btnEnable.setTextSize(14);
        btnEnable.setBackground(roundGrad("#00F0FF", "#38BDF8", 30f, "#FFFFFF", 2));
        LinearLayout.LayoutParams bLp = new LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, 134);
        bLp.setMargins(0, 28, 0, 14);
        btnEnable.setLayoutParams(bLp);
        btnEnable.setOnClickListener(v -> startActivity(new Intent(Settings.ACTION_INPUT_METHOD_SETTINGS)));
        root.addView(btnEnable);

        Button btnSelect = new Button(this);
        btnSelect.setText("2. ACTIVATE ANX JET GLOW");
        btnSelect.setTextColor(Color.WHITE);
        btnSelect.setTypeface(Typeface.DEFAULT_BOLD);
        btnSelect.setTextSize(14);
        btnSelect.setShadowLayer(10f, 0f, 0f, Color.parseColor("#FFFFFF"));
        btnSelect.setBackground(roundGrad("#FF007F", "#8B5CF6", 30f, "#F472B6", 2));
        LinearLayout.LayoutParams sLp = new LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, 134);
        sLp.setMargins(0, 0, 0, 18);
        btnSelect.setLayoutParams(sLp);
        btnSelect.setOnClickListener(v -> {
            InputMethodManager imm = (InputMethodManager) getSystemService(Context.INPUT_METHOD_SERVICE);
            if (imm != null) imm.showInputMethodPicker();
        });
        root.addView(btnSelect);

        SharedPreferences prefs = getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        Switch swVib = new Switch(this);
        swVib.setText("  Key Press Haptic Vibration");
        swVib.setTextColor(Color.parseColor("#E2E8F0"));
        swVib.setTextSize(14);
        swVib.setChecked(prefs.getBoolean(KEY_VIB, true));
        swVib.setPadding(22, 18, 22, 18);
        swVib.setBackground(roundGrad("#0F172A", "#111827", 26f, "#1E293B", 2));
        swVib.setOnCheckedChangeListener((btn, checked) -> prefs.edit().putBoolean(KEY_VIB, checked).apply());
        root.addView(swVib);

        LinearLayout addRow = new LinearLayout(this);
        addRow.setOrientation(LinearLayout.HORIZONTAL);
        addRow.setGravity(Gravity.CENTER_VERTICAL);
        LinearLayout.LayoutParams arLp = new LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        arLp.setMargins(0, 24, 0, 10);
        addRow.setLayoutParams(arLp);

        EditText etWord = new EditText(this);
        etWord.setHint("Add custom phrase...");
        etWord.setTextColor(Color.WHITE);
        etWord.setHintTextColor(Color.parseColor("#64748B"));
        etWord.setBackground(roundGrad("#0B1120", "#0F172A", 24f, "#00F0FF", 2));
        etWord.setPadding(28, 22, 28, 22);
        LinearLayout.LayoutParams etLp = new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
        etLp.setMargins(0, 0, 14, 0);
        etWord.setLayoutParams(etLp);
        addRow.addView(etWord);

        Button btnAdd = new Button(this);
        btnAdd.setText("ADD +");
        btnAdd.setTextColor(Color.WHITE);
        btnAdd.setTypeface(Typeface.DEFAULT_BOLD);
        btnAdd.setBackground(roundGrad("#10B981", "#059669", 24f, "#6EE7B7", 2));
        btnAdd.setPadding(36, 0, 36, 0);
        addRow.addView(btnAdd);
        root.addView(addRow);

        TextView hint = new TextView(this);
        hint.setText("Saved Quick Words (Tap to Edit • Long-press to Delete):");
        hint.setTextColor(Color.parseColor("#94A3B8"));
        hint.setTextSize(12);
        hint.setPadding(8, 16, 0, 10);
        root.addView(hint);

        wordsList = loadWords(this);
        ListView lv = new ListView(this);
        lv.setBackground(roundGrad("#0A0F1E", "#0F172A", 28f, "#1E293B", 2));
        lv.setDividerHeight(1);
        adapter = new ArrayAdapter<String>(this, android.R.layout.simple_list_item_1, wordsList) {
            @Override
            public View getView(int position, View convertView, ViewGroup parent) {
                TextView tv = (TextView) super.getView(position, convertView, parent);
                tv.setTextColor(Color.parseColor("#7DD3FC"));
                tv.setShadowLayer(6f, 0f, 0f, Color.parseColor("#00F0FF"));
                tv.setTextSize(14);
                tv.setPadding(28, 24, 28, 24);
                return tv;
            }
        };
        lv.setAdapter(adapter);
        lv.setLayoutParams(new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));
        root.addView(lv);

        btnAdd.setOnClickListener(v -> {
            String txt = etWord.getText().toString().trim().toUpperCase();
            if (!txt.isEmpty()) {
                wordsList.add(0, txt);
                saveWords(this, wordsList);
                adapter.notifyDataSetChanged();
                etWord.setText("");
                Toast.makeText(this, "SAVED: " + txt, Toast.LENGTH_SHORT).show();
            }
        });

        lv.setOnItemClickListener((parent, view, pos, id) -> {
            String oldVal = wordsList.get(pos);
            EditText input = new EditText(this);
            input.setText(oldVal);
            new AlertDialog.Builder(this)
                .setTitle("Edit Quick Word")
                .setView(input)
                .setPositiveButton("SAVE", (d, w) -> {
                    String updated = input.getText().toString().trim().toUpperCase();
                    if (!updated.isEmpty()) {
                        wordsList.set(pos, updated);
                        saveWords(this, wordsList);
                        adapter.notifyDataSetChanged();
                    }
                })
                .setNegativeButton("CANCEL", null)
                .show();
        });

        lv.setOnItemLongClickListener((parent, view, pos, id) -> {
            String removed = wordsList.remove(pos);
            saveWords(this, wordsList);
            adapter.notifyDataSetChanged();
            Toast.makeText(this, "DELETED: " + removed, Toast.LENGTH_SHORT).show();
            return true;
        });

        setContentView(root);
    }
}
EOF

echo "[4/6] Creating AnxJetIME.java (v3.0 Glowing Text + 3D Neon Graphics)..."
cat > "$APP_DIR/src/$PKG/AnxJetIME.java" << 'EOF'
package com.anx.jetkeyboard;

import android.content.Context;
import android.content.SharedPreferences;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.inputmethodservice.InputMethodService;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.view.Gravity;
import android.view.MotionEvent;
import android.view.View;
import android.view.inputmethod.InputConnection;
import android.widget.HorizontalScrollView;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.util.ArrayList;
import java.util.List;

public class AnxJetIME extends InputMethodService {

    private boolean isCaps = true;
    private boolean isSym = false;
    private TextView capsBtn;
    private Vibrator vibrator;
    private SharedPreferences prefs;
    private final List<TextView> letterKeys = new ArrayList<>();
    private final Handler handler = new Handler(Looper.getMainLooper());
    private Runnable deleteRunnable;

    private GradientDrawable key3D(String topColor, String bottomColor, String stroke, float radius, int sw) {
        GradientDrawable gd = new GradientDrawable(
            GradientDrawable.Orientation.TOP_BOTTOM,
            new int[]{Color.parseColor(topColor), Color.parseColor(bottomColor)}
        );
        gd.setCornerRadius(radius);
        if (stroke != null) gd.setStroke(sw, Color.parseColor(stroke));
        return gd;
    }

    private void tick() {
        if (prefs != null && !prefs.getBoolean(MainActivity.KEY_VIB, true)) return;
        if (vibrator == null || !vibrator.hasVibrator()) return;
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                vibrator.vibrate(VibrationEffect.createOneShot(12, VibrationEffect.DEFAULT_AMPLITUDE));
            } else {
                vibrator.vibrate(12);
            }
        } catch (Exception ignored) {}
    }

    private void animatePress(View v, boolean down) {
        float s = down ? 0.90f : 1.0f;
        v.animate().scaleX(s).scaleY(s).setDuration(45).start();
    }

    @Override
    public View onCreateInputView() {
        vibrator = (Vibrator) getSystemService(Context.VIBRATOR_SERVICE);
        prefs = getSharedPreferences("AnxJetPrefsV3", Context.MODE_PRIVATE);
        return buildKeyboard();
    }

    private View buildKeyboard() {
        letterKeys.clear();
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setBackground(new GradientDrawable(
            GradientDrawable.Orientation.TOP_BOTTOM,
            new int[]{Color.parseColor("#04060D"), Color.parseColor("#090C1C")}
        ));
        root.setPadding(8, 0, 8, 18);

        // RGB Glowing Top Accent Strip
        View strip = new View(this);
        strip.setBackground(new GradientDrawable(
            GradientDrawable.Orientation.LEFT_RIGHT,
            new int[]{Color.parseColor("#00F0FF"), Color.parseColor("#8B5CF6"), Color.parseColor("#FF007F")}
        ));
        LinearLayout.LayoutParams stripLp = new LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT, 6);
        stripLp.setMargins(0, 0, 0, 10);
        strip.setLayoutParams(stripLp);
        root.addView(strip);

        // Quick Text Neon Glowing Chip Bar
        HorizontalScrollView hsv = new HorizontalScrollView(this);
        hsv.setHorizontalScrollBarEnabled(false);
        LinearLayout quickBar = new LinearLayout(this);
        quickBar.setOrientation(LinearLayout.HORIZONTAL);
        List<String> words = MainActivity.loadWords(this);
        for (String w : words) {
            TextView chip = new TextView(this);
            chip.setText(w);
            chip.setTextSize(12);
            chip.setTypeface(Typeface.DEFAULT_BOLD);
            chip.setTextColor(Color.parseColor("#E0F2FE"));
            chip.setShadowLayer(12f, 0f, 0f, Color.parseColor("#00F0FF"));
            chip.setBackground(key3D("#0F1D3A", "#080E1E", "#00F0FF", 28f, 2));
            chip.setGravity(Gravity.CENTER);
            chip.setPadding(24, 12, 24, 12);
            LinearLayout.LayoutParams cp = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT, 82);
            cp.setMargins(6, 2, 6, 10);
            chip.setLayoutParams(cp);
            chip.setOnTouchListener((v, e) -> {
                if (e.getAction() == MotionEvent.ACTION_DOWN) {
                    tick();
                    animatePress(v, true);
                    v.setBackground(key3D("#00F0FF", "#38BDF8", "#FFFFFF", 28f, 3));
                    ((TextView) v).setTextColor(Color.parseColor("#030712"));
                    InputConnection ic = getCurrentInputConnection();
                    if (ic != null) ic.commitText((isCaps ? w.toUpperCase() : w.toLowerCase()) + " ", 1);
                    return true;
                } else if (e.getAction() == MotionEvent.ACTION_UP || e.getAction() == MotionEvent.ACTION_CANCEL) {
                    animatePress(v, false);
                    v.setBackground(key3D("#0F1D3A", "#080E1E", "#00F0FF", 28f, 2));
                    ((TextView) v).setTextColor(Color.parseColor("#E0F2FE"));
                    return true;
                }
                return false;
            });
            quickBar.addView(chip);
        }
        hsv.addView(quickBar);
        root.addView(hsv);

        // Number / Symbol Row with Neon Glow Text
        String numRow = isSym ? "!@#$%^&*()" : "1234567890";
        root.addView(makeRow(numRow, 98, "#101A33", "#090F1E", "#7DD3FC", "#00F0FF", 15, "#1E3A5F"));

        // Main Keyboard Rows
        String[] rows = isSym
            ? new String[]{"~`|\\{}[]<>", "-_=+:;\"'", ".,?/₹€"}
            : new String[]{"QWERTYUIOP", "ASDFGHJKL", "ZXCVBNM"};
        for (String r : rows) {
            root.addView(makeRow(r, 126, "#1A2544", "#0C1224", "#FFFFFF", "#00F0FF", 19, "#2A3F6E"));
        }

        // Bottom Action Row
        LinearLayout bottom = new LinearLayout(this);
        bottom.setOrientation(LinearLayout.HORIZONTAL);
        bottom.setGravity(Gravity.CENTER);

        TextView symBtn = makeKey(isSym ? "ABC" : "?123", 1.3f, 126, "#1E1B4B", "#0F172A", "#E9D5FF", "#A855F7", 14, "#7C3AED");
        symBtn.setOnTouchListener((v, e) -> {
            if (e.getAction() == MotionEvent.ACTION_DOWN) {
                tick();
                isSym = !isSym;
                setInputView(buildKeyboard());
                return true;
            }
            return false;
        });
        bottom.addView(symBtn);

        capsBtn = makeKey(
            isCaps ? "CAPS" : "caps",
            1.25f, 126,
            isCaps ? "#00F0FF" : "#1A2544",
            isCaps ? "#0284C7" : "#0C1224",
            isCaps ? "#030712" : "#E2E8F0",
            isCaps ? "#FFFFFF" : "#00F0FF",
            13, "#00F0FF"
        );
        capsBtn.setOnTouchListener((v, e) -> {
            if (e.getAction() == MotionEvent.ACTION_DOWN) {
                tick();
                isCaps = !isCaps;
                capsBtn.setText(isCaps ? "CAPS" : "caps");
                capsBtn.setBackground(key3D(isCaps ? "#00F0FF" : "#1A2544", isCaps ? "#0284C7" : "#0C1224", "#00F0FF", 20f, 2));
                capsBtn.setTextColor(Color.parseColor(isCaps ? "#030712" : "#E2E8F0"));
                capsBtn.setShadowLayer(14f, 0f, 0f, Color.parseColor(isCaps ? "#FFFFFF" : "#00F0FF"));
                for (TextView lk : letterKeys) {
                    String t = lk.getText().toString();
                    lk.setText(isCaps ? t.toUpperCase() : t.toLowerCase());
                }
                return true;
            }
            return false;
        });
        bottom.addView(capsBtn);

        TextView space = makeKey("⚡ ANX JET ⚡", 2.9f, 126, "#0F1D3A", "#070D1D", "#E0F2FE", "#00F0FF", 13, "#00F0FF");
        space.setOnTouchListener((v, e) -> {
            if (e.getAction() == MotionEvent.ACTION_DOWN) {
                tick();
                animatePress(v, true);
                v.setBackground(key3D("#00F0FF", "#8B5CF6", "#FFFFFF", 20f, 3));
                InputConnection ic = getCurrentInputConnection();
                if (ic != null) ic.commitText(" ", 1);
                return true;
            } else if (e.getAction() == MotionEvent.ACTION_UP || e.getAction() == MotionEvent.ACTION_CANCEL) {
                animatePress(v, false);
                v.setBackground(key3D("#0F1D3A", "#070D1D", "#00F0FF", 20f, 2));
                return true;
            }
            return false;
        });
        bottom.addView(space);

        TextView del = makeKey("⌫", 1.3f, 126, "#BE123C", "#881337", "#FFE4E6", "#FF007F", 18, "#FB7185");
        deleteRunnable = new Runnable() {
            @Override
            public void run() {
                InputConnection ic = getCurrentInputConnection();
                if (ic != null) ic.deleteSurroundingText(1, 0);
                handler.postDelayed(this, 40);
            }
        };
        del.setOnTouchListener((v, e) -> {
            if (e.getAction() == MotionEvent.ACTION_DOWN) {
                tick();
                animatePress(v, true);
                v.setBackground(key3D("#FF007F", "#F43F5E", "#FFFFFF", 20f, 3));
                InputConnection ic = getCurrentInputConnection();
                if (ic != null) ic.deleteSurroundingText(1, 0);
                handler.postDelayed(deleteRunnable, 280);
                return true;
            } else if (e.getAction() == MotionEvent.ACTION_UP || e.getAction() == MotionEvent.ACTION_CANCEL) {
                animatePress(v, false);
                v.setBackground(key3D("#BE123C", "#881337", "#FB7185", 20f, 2));
                handler.removeCallbacks(deleteRunnable);
                return true;
            }
            return false;
        });
        bottom.addView(del);

        TextView enter = makeKey("↵", 1.25f, 126, "#059669", "#065F46", "#D1FAE5", "#34D399", 20, "#34D399");
        enter.setOnTouchListener((v, e) -> {
            if (e.getAction() == MotionEvent.ACTION_DOWN) {
                tick();
                animatePress(v, true);
                v.setBackground(key3D("#10B981", "#34D399", "#FFFFFF", 20f, 3));
                InputConnection ic = getCurrentInputConnection();
                if (ic != null) ic.commitText("\n", 1);
                return true;
            } else if (e.getAction() == MotionEvent.ACTION_UP || e.getAction() == MotionEvent.ACTION_CANCEL) {
                animatePress(v, false);
                v.setBackground(key3D("#059669", "#065F46", "#34D399", 20f, 2));
                return true;
            }
            return false;
        });
        bottom.addView(enter);

        root.addView(bottom);
        return root;
    }

    private LinearLayout makeRow(String chars, int h, String cTop, String cBot, String fg, String glow, int textSize, String stroke) {
        LinearLayout row = new LinearLayout(this);
        row.setOrientation(LinearLayout.HORIZONTAL);
        row.setGravity(Gravity.CENTER);
        for (char c : chars.toCharArray()) {
            String raw = String.valueOf(c);
            String label = (Character.isLetter(c) && !isCaps) ? raw.toLowerCase() : raw.toUpperCase();
            TextView k = makeKey(label, 1f, h, cTop, cBot, fg, glow, textSize, stroke);
            if (Character.isLetter(c)) letterKeys.add(k);
            k.setOnTouchListener((v, e) -> {
                if (e.getAction() == MotionEvent.ACTION_DOWN) {
                    tick();
                    animatePress(v, true);
                    v.setBackground(key3D("#00F0FF", "#8B5CF6", "#FFFFFF", 20f, 3));
                    ((TextView) v).setTextColor(Color.parseColor("#030712"));
                    ((TextView) v).setShadowLayer(16f, 0f, 0f, Color.parseColor("#FFFFFF"));
                    InputConnection ic = getCurrentInputConnection();
                    if (ic != null) {
                        String out = (Character.isLetter(c) && isCaps) ? raw.toUpperCase() : raw.toLowerCase();
                        ic.commitText(out, 1);
                    }
                    return true;
                } else if (e.getAction() == MotionEvent.ACTION_UP || e.getAction() == MotionEvent.ACTION_CANCEL) {
                    animatePress(v, false);
                    v.setBackground(key3D(cTop, cBot, stroke, 20f, 2));
                    ((TextView) v).setTextColor(Color.parseColor(fg));
                    ((TextView) v).setShadowLayer(14f, 0f, 0f, Color.parseColor(glow));
                    return true;
                }
                return false;
            });
            row.addView(k);
        }
        return row;
    }

    private TextView makeKey(String label, float weight, int height, String cTop, String cBot, String fg, String glow, int textSize, String stroke) {
        TextView tv = new TextView(this);
        tv.setText(label);
        tv.setTextSize(textSize);
        tv.setTypeface(Typeface.DEFAULT_BOLD);
        tv.setTextColor(Color.parseColor(fg));
        tv.setShadowLayer(14f, 0f, 0f, Color.parseColor(glow));
        tv.setBackground(key3D(cTop, cBot, stroke, 20f, 2));
        tv.setGravity(Gravity.CENTER);
        tv.setLayerType(View.LAYER_TYPE_SOFTWARE, null);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(0, height, weight);
        lp.setMargins(4, 5, 4, 5);
        tv.setLayoutParams(lp);
        return tv;
    }
}
EOF

echo "[5/6] Compiling & Packaging APK..."
rm -rf "$APP_DIR/build/*"
aapt2 compile --dir "$APP_DIR/res" -o "$APP_DIR/build/res.zip"
aapt2 link -I "$APP_DIR/android.jar" \
    --manifest "$APP_DIR/AndroidManifest.xml" \
    -o "$APP_DIR/build/unsigned.apk" \
    "$APP_DIR/build/res.zip" \
    --java "$APP_DIR/build/gen"

javac -source 8 -target 8 -classpath "$APP_DIR/android.jar" \
    -d "$APP_DIR/build/classes" \
    "$APP_DIR/src/$PKG/"*.java \
    "$APP_DIR/build/gen/com/anx/jetkeyboard/R.java"

d8 --output "$APP_DIR/build" "$APP_DIR/build/classes/$PKG/"*.class
cd "$APP_DIR/build"
zip -u unsigned.apk classes.dex

echo "[6/6] Signing APK..."
if [ ! -f "$APP_DIR/debug.keystore" ]; then
    keytool -genkey -v -keystore "$APP_DIR/debug.keystore" -storepass android \
        -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048 -validity 10000 \
        -dname "CN=ANX,O=ANX,C=IN"
fi

apksigner sign --ks "$APP_DIR/debug.keystore" --ks-pass pass:android \
    --out "$APP_DIR/ANX-JET-KEYBOARD.apk" unsigned.apk

echo "DONE! Ready APK: $APP_DIR/ANX-JET-KEYBOARD.apk"
