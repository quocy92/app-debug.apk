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
