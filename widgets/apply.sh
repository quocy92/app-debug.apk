#!/usr/bin/env bash
# Tự chứa: tạo toàn bộ widget (Java + XML) trong project Android do Capacitor sinh ra,
# rồi khai báo vào AndroidManifest. Không phụ thuộc file nào khác trong thư mục widgets/.
set -e
APP=android/app/src/main
JAVA="$APP/java/com/lichamviet/app"
mkdir -p "$JAVA" "$APP/res/layout" "$APP/res/xml" "$APP/res/drawable"
cat > "$JAVA/Lunar.java" <<'__END_FILE__'
package com.lichamviet.app;

import java.util.Calendar;
import java.util.HashMap;
import java.util.Map;

/** Thuật toán âm lịch Việt Nam (Hồ Ngọc Đức), múi giờ +7. */
final class Lunar {
    static final String[] CAN = {"Giáp","Ất","Bính","Đinh","Mậu","Kỷ","Canh","Tân","Nhâm","Quý"};
    static final String[] CHI = {"Tý","Sửu","Dần","Mão","Thìn","Tỵ","Ngọ","Mùi","Thân","Dậu","Tuất","Hợi"};
    static final String[] DOW = {"Chủ nhật","Thứ hai","Thứ ba","Thứ tư","Thứ năm","Thứ sáu","Thứ bảy"};
    static final double TZ = 7.0 / 24;
    static final Map<String, String> SOLAR = new HashMap<>();
    static final Map<String, String> LUNAR = new HashMap<>();
    static {
        String[][] s = {{"1/1","Tết Dương lịch"},{"14/2","Valentine"},{"8/3","Quốc tế Phụ nữ"},{"30/4","Giải phóng miền Nam"},
            {"1/5","Quốc tế Lao động"},{"1/6","Quốc tế Thiếu nhi"},{"2/9","Quốc khánh"},{"20/10","Phụ nữ Việt Nam"},
            {"20/11","Nhà giáo Việt Nam"},{"24/12","Đêm Giáng sinh"},{"25/12","Giáng sinh"}};
        String[][] l = {{"1/1","Tết Nguyên Đán"},{"15/1","Rằm tháng Giêng"},{"3/3","Tết Hàn thực"},{"10/3","Giỗ Tổ Hùng Vương"},
            {"15/4","Phật Đản"},{"5/5","Tết Đoan Ngọ"},{"15/7","Vu Lan"},{"15/8","Tết Trung thu"},{"23/12","Ông Táo chầu trời"}};
        for (String[] x : s) SOLAR.put(x[0], x[1]);
        for (String[] x : l) LUNAR.put(x[0], x[1]);
    }

    static int INT(double x) { return (int) Math.floor(x); }

    static int jdFromDate(int dd, int mm, int yy) {
        int a = INT((14 - mm) / 12.0), y = yy + 4800 - a, m = mm + 12 * a - 3;
        int jd = dd + INT((153 * m + 2) / 5.0) + 365 * y + INT(y / 4.0) - INT(y / 100.0) + INT(y / 400.0) - 32045;
        if (jd < 2299161) jd = dd + INT((153 * m + 2) / 5.0) + 365 * y + INT(y / 4.0) - 32083;
        return jd;
    }

    static double newMoon(int k) {
        double T = k / 1236.85, T2 = T * T, T3 = T2 * T, dr = Math.PI / 180;
        double J = 2415020.75933 + 29.53058868 * k + 0.0001178 * T2 - 0.000000155 * T3
                + 0.00033 * Math.sin((166.56 + 132.87 * T - 0.009173 * T2) * dr);
        double M = 359.2242 + 29.10535608 * k - 0.0000333 * T2 - 0.00000347 * T3;
        double Mp = 306.0253 + 385.81691806 * k + 0.0107306 * T2 + 0.00001236 * T3;
        double F = 21.2964 + 390.67050646 * k - 0.0016528 * T2 - 0.00000239 * T3;
        double C = (0.1734 - 0.000393 * T) * Math.sin(M * dr) + 0.0021 * Math.sin(2 * dr * M)
                - 0.4068 * Math.sin(Mp * dr) + 0.0161 * Math.sin(dr * 2 * Mp) - 0.0004 * Math.sin(dr * 3 * Mp)
                + 0.0104 * Math.sin(dr * 2 * F) - 0.0051 * Math.sin(dr * (M + Mp)) - 0.0074 * Math.sin(dr * (M - Mp))
                + 0.0004 * Math.sin(dr * (2 * F + M)) - 0.0004 * Math.sin(dr * (2 * F - M))
                - 0.0006 * Math.sin(dr * (2 * F + Mp)) + 0.0010 * Math.sin(dr * (2 * F - Mp))
                + 0.0005 * Math.sin(dr * (2 * Mp + M));
        double dt = T < -11 ? 0.001 + 0.000839 * T + 0.0002261 * T2 - 0.00000845 * T3 - 0.000000081 * T * T3
                : -0.000278 + 0.000265 * T + 0.000262 * T2;
        return J + C - dt;
    }

    static double sunLong(double jdn) {
        double T = (jdn - 2451545.0) / 36525, T2 = T * T, dr = Math.PI / 180;
        double M = 357.5291 + 35999.0503 * T - 0.0001559 * T2 - 0.00000048 * T * T2;
        double L0 = 280.46645 + 36000.76983 * T + 0.0003032 * T2;
        double DL = (1.9146 - 0.004817 * T - 0.000014 * T2) * Math.sin(dr * M)
                + (0.019993 - 0.000101 * T) * Math.sin(dr * 2 * M) + 0.00029 * Math.sin(dr * 3 * M);
        double L = (L0 + DL) * dr;
        return L - Math.PI * 2 * INT(L / (Math.PI * 2));
    }

    static int sunSeg(double jd, int n) { return INT(sunLong(jd - 0.5 - TZ) / Math.PI * n); }
    static int nmDay(int k) { return INT(newMoon(k) + 0.5 + TZ); }

    static int month11(int yy) {
        int off = jdFromDate(31, 12, yy) - 2415021;
        int k = INT(off / 29.530588853);
        int nm = nmDay(k);
        if (sunSeg(nm, 6) >= 9) nm = nmDay(k - 1);
        return nm;
    }

    static int leapOff(int a11) {
        int k = INT((a11 - 2415021.076998695) / 29.530588853 + 0.5);
        int last, i = 1, arc = sunSeg(nmDay(k + i), 6);
        do { last = arc; i++; arc = sunSeg(nmDay(k + i), 6); } while (arc != last && i < 14);
        return i - 1;
    }

    /** Trả về {ngày âm, tháng âm, năm âm, nhuận(0/1), jd}. */
    static int[] s2l(int dd, int mm, int yy) {
        int dn = jdFromDate(dd, mm, yy);
        int k = INT((dn - 2415021.076998695) / 29.530588853);
        int ms = nmDay(k + 1);
        if (ms > dn) ms = nmDay(k);
        int a11 = month11(yy), b11 = a11, ly;
        if (a11 >= ms) { ly = yy; a11 = month11(yy - 1); } else { ly = yy + 1; b11 = month11(yy + 1); }
        int ld = dn - ms + 1, diff = INT((ms - a11) / 29.0), leap = 0, lm = diff + 11;
        if (b11 - a11 > 365) {
            int lo = leapOff(a11);
            if (diff >= lo) { lm = diff + 10; if (diff == lo) leap = 1; }
        }
        if (lm > 12) lm -= 12;
        if (lm >= 11 && diff < 4) ly -= 1;
        return new int[]{ld, lm, ly, leap, dn};
    }

    static int[] of(Calendar c) {
        return s2l(c.get(Calendar.DAY_OF_MONTH), c.get(Calendar.MONTH) + 1, c.get(Calendar.YEAR));
    }

    static String yearCC(int y) { return CAN[(y + 6) % 10] + " " + CHI[(y + 8) % 12]; }
    static String dayCC(int jd) { return CAN[(jd + 9) % 10] + " " + CHI[(jd + 1) % 12]; }
    static String dow(Calendar c) { return DOW[c.get(Calendar.DAY_OF_WEEK) - 1]; }

    static String holiday(Calendar c) {
        int[] l = of(c);
        String s = SOLAR.get(c.get(Calendar.DAY_OF_MONTH) + "/" + (c.get(Calendar.MONTH) + 1));
        if (s != null) return s;
        return l[3] == 0 ? LUNAR.get(l[0] + "/" + l[1]) : null;
    }

    /** Sự kiện gần nhất kể từ hôm nay: {tên, số ngày còn lại} hoặc null. */
    static String[] next(Calendar today) {
        for (int i = 0; i < 400; i++) {
            Calendar c = (Calendar) today.clone();
            c.add(Calendar.DAY_OF_YEAR, i);
            String h = holiday(c);
            if (h != null) return new String[]{h, String.valueOf(i)};
        }
        return null;
    }
}
__END_FILE__
cat > "$JAVA/MidnightReceiver.java" <<'__END_FILE__'
package com.lichamviet.app;

import android.app.AlarmManager;
import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.content.BroadcastReceiver;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import java.util.Calendar;

/** Làm mới widget ngay sau 0 giờ để đổi sang ngày mới. */
public class MidnightReceiver extends BroadcastReceiver {
    static void schedule(Context c) {
        Calendar t = Calendar.getInstance();
        t.add(Calendar.DAY_OF_YEAR, 1);
        t.set(Calendar.HOUR_OF_DAY, 0);
        t.set(Calendar.MINUTE, 0);
        t.set(Calendar.SECOND, 5);
        t.set(Calendar.MILLISECOND, 0);
        PendingIntent p = PendingIntent.getBroadcast(c, 1, new Intent(c, MidnightReceiver.class),
                PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
        AlarmManager a = (AlarmManager) c.getSystemService(Context.ALARM_SERVICE);
        if (a != null) a.set(AlarmManager.RTC, t.getTimeInMillis(), p);
    }

    @Override
    public void onReceive(Context c, Intent i) {
        AppWidgetManager m = AppWidgetManager.getInstance(c);
        refresh(c, m, new Widget2x2());
        refresh(c, m, new Widget4x2());
        refresh(c, m, new Widget4x4());
        schedule(c);
    }

    private void refresh(Context c, AppWidgetManager m, WidgetBase w) {
        int[] ids = m.getAppWidgetIds(new ComponentName(c, w.getClass()));
        if (ids.length > 0) w.onUpdate(c, m, ids);
    }
}
__END_FILE__
cat > "$JAVA/Widget2x2.java" <<'__END_FILE__'
package com.lichamviet.app;

import android.content.Context;
import android.widget.RemoteViews;
import java.util.Calendar;

public class Widget2x2 extends WidgetBase {
    @Override
    RemoteViews build(Context c) {
        Calendar t = Calendar.getInstance();
        int[] l = Lunar.of(t);
        RemoteViews v = new RemoteViews(c.getPackageName(), R.layout.widget_2x2);
        v.setTextViewText(R.id.w_dow, Lunar.dow(t));
        v.setTextViewText(R.id.w_day, String.valueOf(t.get(Calendar.DAY_OF_MONTH)));
        v.setTextViewText(R.id.w_lunar, "Âm lịch " + l[0] + "/" + l[1] + (l[3] == 1 ? " nhuận" : ""));
        v.setTextViewText(R.id.w_cc, "Ngày " + Lunar.dayCC(l[4]));
        return v;
    }
}
__END_FILE__
cat > "$JAVA/Widget4x2.java" <<'__END_FILE__'
package com.lichamviet.app;

import android.content.Context;
import android.widget.RemoteViews;
import java.util.Calendar;

public class Widget4x2 extends WidgetBase {
    @Override
    RemoteViews build(Context c) {
        Calendar t = Calendar.getInstance();
        int[] l = Lunar.of(t);
        RemoteViews v = new RemoteViews(c.getPackageName(), R.layout.widget_4x2);
        v.setTextViewText(R.id.w_dow, Lunar.dow(t));
        v.setTextViewText(R.id.w_day, String.valueOf(t.get(Calendar.DAY_OF_MONTH)));
        v.setTextViewText(R.id.w_month, "Tháng " + (t.get(Calendar.MONTH) + 1));
        v.setTextViewText(R.id.w_lunar, "Âm lịch " + l[0] + "/" + l[1] + (l[3] == 1 ? " nhuận" : ""));
        v.setTextViewText(R.id.w_cc, "Ngày " + Lunar.dayCC(l[4]));
        v.setTextViewText(R.id.w_year, "Năm " + Lunar.yearCC(l[2]));
        String[] n = Lunar.next(t);
        String s = "Không có sự kiện";
        if (n != null) s = n[0] + (n[1].equals("0") ? " · hôm nay" : " · còn " + n[1] + " ngày");
        v.setTextViewText(R.id.w_next, s);
        return v;
    }
}
__END_FILE__
cat > "$JAVA/Widget4x4.java" <<'__END_FILE__'
package com.lichamviet.app;

import android.content.Context;
import android.graphics.Color;
import android.text.SpannableString;
import android.graphics.Typeface;
import android.text.style.StyleSpan;
import android.text.style.RelativeSizeSpan;
import android.widget.RemoteViews;
import java.util.Calendar;

public class Widget4x4 extends WidgetBase {
    static final int BLACK = Color.BLACK;

    @Override
    RemoteViews build(Context c) {
        Calendar t = Calendar.getInstance();
        int y = t.get(Calendar.YEAR), m = t.get(Calendar.MONTH), today = t.get(Calendar.DAY_OF_MONTH);
        RemoteViews v = new RemoteViews(c.getPackageName(), R.layout.widget_4x4);
        int[] tl = Lunar.of(t);
        v.setTextViewText(R.id.w_title, "Tháng " + (m + 1) + " năm " + y);
        v.setTextViewText(R.id.w_sub, "Năm " + Lunar.yearCC(tl[2]));

        Calendar f = Calendar.getInstance();
        f.set(y, m, 1);
        int off = (f.get(Calendar.DAY_OF_WEEK) + 5) % 7; // thứ hai = 0
        int days = f.getActualMaximum(Calendar.DAY_OF_MONTH);

        for (int r = 0; r < 6; r++) {
            for (int col = 0; col < 7; col++) {
                int id = c.getResources().getIdentifier("c_" + r + "_" + col, "id", c.getPackageName());
                int d = r * 7 + col - off + 1;
                if (d < 1 || d > days) {
                    v.setTextViewText(id, "");
                    v.setInt(id, "setBackgroundResource", 0);
                    continue;
                }
                int[] l = Lunar.s2l(d, m + 1, y);
                String top = String.valueOf(d);
                String low = l[0] == 1 ? l[0] + "/" + l[1] : String.valueOf(l[0]);
                boolean isToday = d == today;
                SpannableString s = new SpannableString(top + "\n" + low);
                s.setSpan(new RelativeSizeSpan(0.62f), top.length() + 1, s.length(), 0);
                if (l[0] == 1 || l[0] == 15) {
                    s.setSpan(new StyleSpan(Typeface.BOLD), top.length() + 1, s.length(), 0);
                }
                v.setTextViewText(id, s);
                v.setTextColor(id, BLACK);
                v.setInt(id, "setBackgroundResource", isToday ? R.drawable.bg_today : 0);
            }
        }
        return v;
    }
}
__END_FILE__
cat > "$JAVA/WidgetBase.java" <<'__END_FILE__'
package com.lichamviet.app;

import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.Context;
import android.content.Intent;
import android.widget.RemoteViews;

abstract class WidgetBase extends AppWidgetProvider {
    abstract RemoteViews build(Context c);

    @Override
    public void onUpdate(Context c, AppWidgetManager m, int[] ids) {
        for (int id : ids) {
            RemoteViews v = build(c);
            Intent open = c.getPackageManager().getLaunchIntentForPackage(c.getPackageName());
            if (open != null) {
                v.setOnClickPendingIntent(R.id.root, PendingIntent.getActivity(c, 0, open,
                        PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT));
            }
            m.updateAppWidget(id, v);
        }
        MidnightReceiver.schedule(c);
    }

    @Override
    public void onEnabled(Context c) { MidnightReceiver.schedule(c); }
}
__END_FILE__
cat > "$APP/res/drawable/bg_today.xml" <<'__END_FILE__'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#E6E6E6"/>
    <corners android:radius="8dp"/>
</shape>
__END_FILE__
cat > "$APP/res/drawable/bg_widget_light.xml" <<'__END_FILE__'
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#FFFFFF"/>
    <stroke android:width="1dp" android:color="#E3E3E3"/>
    <corners android:radius="22dp"/>
</shape>
__END_FILE__
cat > "$APP/res/layout/widget_2x2.xml" <<'__END_FILE__'
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:id="@+id/root" android:layout_width="match_parent" android:layout_height="match_parent"
    android:orientation="vertical" android:padding="12dp" android:background="@drawable/bg_widget_light">
    <TextView android:id="@+id/w_dow" android:layout_width="wrap_content" android:layout_height="wrap_content"
        android:textColor="#000000" android:textSize="12sp"/>
    <TextView android:id="@+id/w_day" android:layout_width="wrap_content" android:layout_height="0dp"
        android:layout_weight="1" android:gravity="center_vertical" android:textColor="#000000"
        android:textSize="46sp" android:textStyle="bold" android:fontFamily="serif"/>
    <TextView android:id="@+id/w_lunar" android:layout_width="wrap_content" android:layout_height="wrap_content"
        android:textColor="#000000" android:textSize="13sp" android:textStyle="bold"/>
    <TextView android:id="@+id/w_cc" android:layout_width="wrap_content" android:layout_height="wrap_content"
        android:textColor="#000000" android:textSize="11sp"/>
</LinearLayout>
__END_FILE__
cat > "$APP/res/layout/widget_4x2.xml" <<'__END_FILE__'
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:id="@+id/root" android:layout_width="match_parent" android:layout_height="match_parent"
    android:orientation="horizontal" android:gravity="center_vertical" android:padding="14dp"
    android:background="@drawable/bg_widget_light">
    <LinearLayout android:layout_width="wrap_content" android:layout_height="wrap_content"
        android:orientation="vertical" android:gravity="center_horizontal" android:paddingRight="14dp">
        <TextView android:id="@+id/w_dow" android:layout_width="wrap_content" android:layout_height="wrap_content"
            android:textColor="#000000" android:textSize="12sp"/>
        <TextView android:id="@+id/w_day" android:layout_width="wrap_content" android:layout_height="wrap_content"
            android:textColor="#000000" android:textSize="50sp" android:textStyle="bold" android:fontFamily="serif"/>
        <TextView android:id="@+id/w_month" android:layout_width="wrap_content" android:layout_height="wrap_content"
            android:textColor="#000000" android:textSize="12sp"/>
    </LinearLayout>
    <LinearLayout android:layout_width="0dp" android:layout_height="wrap_content" android:layout_weight="1"
        android:orientation="vertical">
        <TextView android:id="@+id/w_lunar" android:layout_width="match_parent" android:layout_height="wrap_content"
            android:textColor="#000000" android:textSize="17sp" android:textStyle="bold" android:maxLines="1"/>
        <TextView android:id="@+id/w_cc" android:layout_width="match_parent" android:layout_height="wrap_content"
            android:textColor="#000000" android:textSize="12sp" android:maxLines="1"/>
        <TextView android:id="@+id/w_year" android:layout_width="match_parent" android:layout_height="wrap_content"
            android:textColor="#000000" android:textSize="12sp" android:maxLines="1"/>
        <TextView android:id="@+id/w_next" android:layout_width="match_parent" android:layout_height="wrap_content"
            android:layout_marginTop="6dp" android:textColor="#000000" android:textSize="12sp" android:maxLines="1"
            android:ellipsize="end"/>
    </LinearLayout>
</LinearLayout>
__END_FILE__
cat > "$APP/res/layout/widget_4x4.xml" <<'__END_FILE__'
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:id="@+id/root" android:layout_width="match_parent" android:layout_height="match_parent"
    android:orientation="vertical" android:padding="12dp" android:background="@drawable/bg_widget_light">
  <LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="horizontal">
    <TextView android:id="@+id/w_title" android:layout_width="0dp" android:layout_height="wrap_content" android:layout_weight="1" android:textColor="#000000" android:textSize="17sp" android:textStyle="bold" android:fontFamily="serif"/>
    <TextView android:id="@+id/w_sub" android:layout_width="wrap_content" android:layout_height="wrap_content" android:textColor="#000000" android:textSize="11sp"/>
  </LinearLayout>
  <LinearLayout android:layout_width="match_parent" android:layout_height="wrap_content" android:orientation="horizontal" android:layout_marginTop="6dp">
    <TextView android:layout_width="0dp" android:layout_height="wrap_content" android:layout_weight="1" android:gravity="center" android:text="T2" android:textColor="#000000" android:textSize="10sp"/>
    <TextView android:layout_width="0dp" android:layout_height="wrap_content" android:layout_weight="1" android:gravity="center" android:text="T3" android:textColor="#000000" android:textSize="10sp"/>
    <TextView android:layout_width="0dp" android:layout_height="wrap_content" android:layout_weight="1" android:gravity="center" android:text="T4" android:textColor="#000000" android:textSize="10sp"/>
    <TextView android:layout_width="0dp" android:layout_height="wrap_content" android:layout_weight="1" android:gravity="center" android:text="T5" android:textColor="#000000" android:textSize="10sp"/>
    <TextView android:layout_width="0dp" android:layout_height="wrap_content" android:layout_weight="1" android:gravity="center" android:text="T6" android:textColor="#000000" android:textSize="10sp"/>
    <TextView android:layout_width="0dp" android:layout_height="wrap_content" android:layout_weight="1" android:gravity="center" android:text="T7" android:textColor="#000000" android:textSize="10sp"/>
    <TextView android:layout_width="0dp" android:layout_height="wrap_content" android:layout_weight="1" android:gravity="center" android:text="CN" android:textColor="#000000" android:textSize="10sp"/>
  </LinearLayout>
  <LinearLayout android:layout_width="match_parent" android:layout_height="0dp" android:layout_weight="1" android:orientation="horizontal" android:layout_marginTop="2dp">
    <TextView android:id="@+id/c_0_0" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_0_1" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_0_2" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_0_3" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_0_4" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_0_5" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_0_6" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
  </LinearLayout>
  <LinearLayout android:layout_width="match_parent" android:layout_height="0dp" android:layout_weight="1" android:orientation="horizontal" android:layout_marginTop="2dp">
    <TextView android:id="@+id/c_1_0" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_1_1" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_1_2" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_1_3" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_1_4" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_1_5" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_1_6" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
  </LinearLayout>
  <LinearLayout android:layout_width="match_parent" android:layout_height="0dp" android:layout_weight="1" android:orientation="horizontal" android:layout_marginTop="2dp">
    <TextView android:id="@+id/c_2_0" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_2_1" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_2_2" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_2_3" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_2_4" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_2_5" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_2_6" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
  </LinearLayout>
  <LinearLayout android:layout_width="match_parent" android:layout_height="0dp" android:layout_weight="1" android:orientation="horizontal" android:layout_marginTop="2dp">
    <TextView android:id="@+id/c_3_0" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_3_1" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_3_2" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_3_3" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_3_4" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_3_5" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_3_6" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
  </LinearLayout>
  <LinearLayout android:layout_width="match_parent" android:layout_height="0dp" android:layout_weight="1" android:orientation="horizontal" android:layout_marginTop="2dp">
    <TextView android:id="@+id/c_4_0" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_4_1" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_4_2" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_4_3" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_4_4" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_4_5" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_4_6" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
  </LinearLayout>
  <LinearLayout android:layout_width="match_parent" android:layout_height="0dp" android:layout_weight="1" android:orientation="horizontal" android:layout_marginTop="2dp">
    <TextView android:id="@+id/c_5_0" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_5_1" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_5_2" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_5_3" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_5_4" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_5_5" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
    <TextView android:id="@+id/c_5_6" android:layout_width="0dp" android:layout_height="match_parent" android:layout_weight="1" android:layout_margin="1dp" android:gravity="center" android:textColor="#000000" android:textSize="13sp"/>
  </LinearLayout>
</LinearLayout>
__END_FILE__
cat > "$APP/res/xml/widget_2x2_info.xml" <<'__END_FILE__'
<?xml version="1.0" encoding="utf-8"?>
<appwidget-provider xmlns:android="http://schemas.android.com/apk/res/android"
    android:minWidth="110dp" android:minHeight="110dp"
    android:targetCellWidth="2" android:targetCellHeight="2"
    android:updatePeriodMillis="1800000"
    android:initialLayout="@layout/widget_2x2"
    android:resizeMode="none"
    android:widgetCategory="home_screen"/>
__END_FILE__
cat > "$APP/res/xml/widget_4x2_info.xml" <<'__END_FILE__'
<?xml version="1.0" encoding="utf-8"?>
<appwidget-provider xmlns:android="http://schemas.android.com/apk/res/android"
    android:minWidth="250dp" android:minHeight="110dp"
    android:targetCellWidth="4" android:targetCellHeight="2"
    android:updatePeriodMillis="1800000"
    android:initialLayout="@layout/widget_4x2"
    android:resizeMode="none"
    android:widgetCategory="home_screen"/>
__END_FILE__
cat > "$APP/res/xml/widget_4x4_info.xml" <<'__END_FILE__'
<?xml version="1.0" encoding="utf-8"?>
<appwidget-provider xmlns:android="http://schemas.android.com/apk/res/android"
    android:minWidth="250dp" android:minHeight="250dp"
    android:targetCellWidth="4" android:targetCellHeight="4"
    android:updatePeriodMillis="1800000"
    android:initialLayout="@layout/widget_4x4"
    android:resizeMode="none"
    android:widgetCategory="home_screen"/>
__END_FILE__

python3 - "$APP/AndroidManifest.xml" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
if "Widget2x2" not in s:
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

# Kiểm tra cú pháp XML trước khi build để báo lỗi rõ ràng
python3 - "$APP" <<'PY'
import sys, glob, xml.dom.minidom
bad = 0
for f in glob.glob(sys.argv[1] + "/res/*/*.xml") + [sys.argv[1] + "/AndroidManifest.xml"]:
    try:
        xml.dom.minidom.parse(f)
    except Exception as e:
        print("XML lỗi:", f, e); bad = 1
sys.exit(bad)
PY
echo "Đã thêm widget 2x2, 4x2, 4x4."
