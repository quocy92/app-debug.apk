#!/usr/bin/env bash
# Chép widget vào project Android do Capacitor tạo ra, rồi khai báo trong AndroidManifest.
set -e
APP=android/app/src/main
cp widgets/java/*.java "$APP/java/com/lichamviet/app/"
cp -r widgets/res/* "$APP/res/"
python3 - "$APP/AndroidManifest.xml" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
if "Widget2x2" in s:
    sys.exit(0)
def rec(name, info):
    return f'''
        <receiver android:name=".{name}" android:exported="true">
            <intent-filter>
                <action android:name="android.appwidget.action.APPWIDGET_UPDATE" />
            </intent-filter>
            <meta-data android:name="android.appwidget.provider" android:resource="@xml/{info}" />
        </receiver>'''
snippet = rec("Widget2x2", "widget_2x2_info") + rec("Widget4x2", "widget_4x2_info") + rec("Widget4x4", "widget_4x4_info") \
    + '\n        <receiver android:name=".MidnightReceiver" android:exported="false" />\n    '
s = s.replace("</application>", snippet + "</application>", 1)
open(p, "w", encoding="utf-8").write(s)
PY
echo "Đã thêm widget 2x2, 4x2, 4x4."
