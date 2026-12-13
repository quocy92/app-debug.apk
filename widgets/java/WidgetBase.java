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
