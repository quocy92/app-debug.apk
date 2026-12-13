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
