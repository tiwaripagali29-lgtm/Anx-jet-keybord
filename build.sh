#!/bin/bash
set -e

APP_DIR="$HOME/anx-jet"
PKG="com/anx/jetkeyboard"
mkdir -p "$APP_DIR/src/$PKG" "$APP_DIR/res/xml" "$APP_DIR/res/layout" "$APP_DIR/res/values" "$APP_DIR/build"

# Check android.jar
if [ ! -f "$APP_DIR/android.jar" ]; then
    echo "[!] android.jar nahi mila! Please android.jar (API 33/34) ko $APP_DIR/android.jar me rakhein."
    exit 1
fi

echo "[1/6] Creating AndroidManifest.xml..."
cat > "$APP_DIR/AndroidManifest.xml" << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.anx.jetkeyboard"
    android:versionCode="1"
    android:versionName="1.0">

    <uses-sdk android:minSdkVersion="21" android:targetSdkVersion="34" />

    <application android:label="ANX JET KEYBOARD">
        <activity
            android:name=".MainActivity"
            android:exported="true">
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
        android:label="English (ALL CAPS Fast)"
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
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.graphics.Color;
import android.os.Bundle;
import android.provider.Settings;
import android.view.View;
import android.view.inputmethod.InputMethodManager;
import android.widget.*;
import org.json.JSONArray;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public class MainActivity extends Activity {

    private static final String PREFS = "AnxJetPrefs";
    private static final String KEY_WORDS = "saved_words";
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
        JSONArray arr = new JSONArray(list);
        prefs.edit().putString(KEY_WORDS, arr.toString()).apply();
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setBackgroundColor(Color.parseColor("#0D1117"));
        root.setPadding(40, 50, 40, 40);

        TextView title = new TextView(this);
        title.setText("ANX JET KEYBOARD");
        title.setTextColor(Color.parseColor("#00F0FF"));
        title.setTextSize(26);
        root.addView(title);

        TextView sub = new TextView(this);
        sub.setText("Ultra-Fast ALL CAPS System Keyboard");
        sub.setTextColor(Color.parseColor("#8B949E"));
        sub.setPadding(0, 0, 0, 30);
        root.addView(sub);

        Button btnEnable = new Button(this);
        btnEnable.setText("1. ENABLE KEYBOARD (PERMISSION)");
        btnEnable.setBackgroundColor(Color.parseColor("#00F0FF"));
        btnEnable.setTextColor(Color.BLACK);
        btnEnable.setOnClickListener(v -> startActivity(new Intent(Settings.ACTION_INPUT_METHOD_SETTINGS)));
        root.addView(btnEnable);

        Button btnSelect = new Button(this);
        btnSelect.setText("2. ACTIVATE ANX JET KEYBOARD");
        btnSelect.setBackgroundColor(Color.parseColor("#FF007F"));
        btnSelect.setTextColor(Color.WHITE);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        lp.setMargins(0, 16, 0, 24);
        btnSelect.setLayoutParams(lp);
        btnSelect.setOnClickListener(v -> {
            InputMethodManager imm = (InputMethodManager) getSystemService(Context.INPUT_METHOD_SERVICE);
            if (imm != null) imm.showInputMethodPicker();
        });
        root.addView(btnSelect);

        LinearLayout addRow = new LinearLayout(this);
        addRow.setOrientation(LinearLayout.HORIZONTAL);
        EditText etWord = new EditText(this);
        etWord.setHint("Add custom phrase...");
        etWord.setTextColor(Color.WHITE);
        etWord.setHintTextColor(Color.parseColor("#8B949E"));
        etWord.setLayoutParams(new LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f));
        Button btnAdd = new Button(this);
        btnAdd.setText("ADD");
        btnAdd.setBackgroundColor(Color.parseColor("#238636"));
        btnAdd.setTextColor(Color.WHITE);
        addRow.addView(etWord);
        addRow.addView(btnAdd);
        root.addView(addRow);

        TextView hint = new TextView(this);
        hint.setText("Saved Words (Long-press to delete):");
        hint.setTextColor(Color.parseColor("#8B949E"));
        hint.setPadding(0, 24, 0, 10);
        root.addView(hint);

        wordsList = loadWords(this);
        ListView lv = new ListView(this);
        lv.setBackgroundColor(Color.parseColor("#161B22"));
        adapter = new ArrayAdapter<>(this, android.R.layout.simple_list_item_1, wordsList);
        lv.setAdapter(adapter);
        lv.setLayoutParams(new LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f));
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

echo "[4/6] Creating AnxJetIME.java..."
cat > "$APP_DIR/src/$PKG/AnxJetIME.java" << 'EOF'
package com.anx.jetkeyboard;

import android.graphics.Color;
import android.inputmethodservice.InputMethodService;
import android.view.Gravity;
import android.view.View;
import android.view.inputmethod.InputConnection;
import android.widget.Button;
import android.widget.HorizontalScrollView;
import android.widget.LinearLayout;
import java.util.List;

public class AnxJetIME extends InputMethodService {

    private boolean isCaps = true;
    private Button capsBtn;

    @Override
    public View onCreateInputView() {
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setBackgroundColor(Color.parseColor("#0D1117"));
        root.setPadding(6, 10, 6, 16);

        // Quick Text Scrollable Bar
        HorizontalScrollView hsv = new HorizontalScrollView(this);
        hsv.setHorizontalScrollBarEnabled(false);
        LinearLayout quickBar = new LinearLayout(this);
        quickBar.setOrientation(LinearLayout.HORIZONTAL);
        List<String> words = MainActivity.loadWords(this);
        for (String w : words) {
            Button chip = new Button(this);
            chip.setText(w);
            chip.setAllCaps(true);
            chip.setTextSize(11);
            chip.setTextColor(Color.parseColor("#00F0FF"));
            chip.setBackgroundColor(Color.parseColor("#161B22"));
            chip.setPadding(18, 8, 18, 8);
            LinearLayout.LayoutParams cp = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT, 90);
            cp.setMargins(5, 4, 5, 8);
            chip.setLayoutParams(cp);
            chip.setOnClickListener(v -> {
                InputConnection ic = getCurrentInputConnection();
                if (ic != null) {
                    String out = isCaps ? w.toUpperCase() : w.toLowerCase();
                    ic.commitText(out + " ", 1);
                }
            });
            quickBar.addView(chip);
        }
        hsv.addView(quickBar);
        root.addView(hsv);

        String[] rows = {"QWERTYUIOP", "ASDFGHJKL", "ZXCVBNM"};
        for (String r : rows) {
            LinearLayout rowLayout = new LinearLayout(this);
            rowLayout.setOrientation(LinearLayout.HORIZONTAL);
            rowLayout.setGravity(Gravity.CENTER);
            for (char c : r.toCharArray()) {
                Button k = makeKey(String.valueOf(c), 1f, "#21262D", "#FFFFFF");
                k.setOnClickListener(v -> {
                    InputConnection ic = getCurrentInputConnection();
                    if (ic != null) {
                        String ch = String.valueOf(c);
                        ic.commitText(isCaps ? ch.toUpperCase() : ch.toLowerCase(), 1);
                    }
                });
                rowLayout.addView(k);
            }
            root.addView(rowLayout);
        }

        // Bottom Row
        LinearLayout bottom = new LinearLayout(this);
        bottom.setOrientation(LinearLayout.HORIZONTAL);

        capsBtn = makeKey("CAPS", 1.3f, "#00F0FF", "#000000");
        capsBtn.setOnClickListener(v -> {
            isCaps = !isCaps;
            capsBtn.setText(isCaps ? "CAPS" : "caps");
            capsBtn.setBackgroundColor(Color.parseColor(isCaps ? "#00F0FF" : "#30363D"));
            capsBtn.setTextColor(isCaps ? Color.BLACK : Color.WHITE);
        });
        bottom.addView(capsBtn);

        Button space = makeKey("SPACE", 3f, "#21262D", "#00F0FF");
        space.setOnClickListener(v -> {
            InputConnection ic = getCurrentInputConnection();
            if (ic != null) ic.commitText(" ", 1);
        });
        bottom.addView(space);

        Button del = makeKey("DEL", 1.2f, "#FF007F", "#FFFFFF");
        del.setOnClickListener(v -> {
            InputConnection ic = getCurrentInputConnection();
            if (ic != null) ic.deleteSurroundingText(1, 0);
        });
        bottom.addView(del);

        Button enter = makeKey("↵", 1.2f, "#238636", "#FFFFFF");
        enter.setOnClickListener(v -> {
            InputConnection ic = getCurrentInputConnection();
            if (ic != null) ic.commitText("\n", 1);
        });
        bottom.addView(enter);

        root.addView(bottom);
        return root;
    }

    private Button makeKey(String label, float weight, String bg, String fg) {
        Button b = new Button(this);
        b.setText(label);
        b.setTextSize(14);
        b.setTextColor(Color.parseColor(fg));
        b.setBackgroundColor(Color.parseColor(bg));
        b.setPadding(0, 0, 0, 0);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(0, 120, weight);
        lp.setMargins(4, 5, 4, 5);
        b.setLayoutParams(lp);
        return b;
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
