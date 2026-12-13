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
