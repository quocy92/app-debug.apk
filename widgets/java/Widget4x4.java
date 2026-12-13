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
