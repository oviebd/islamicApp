package com.habiburrahmanovie.sunnahamol

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject

/** The next prayer, alone or with the three of today. */
abstract class SunnahWidget(private val wide: Boolean) : AppWidgetProvider() {

    override fun onUpdate(c: Context, manager: AppWidgetManager, ids: IntArray) {
        val views = views(c, wide)
        ids.forEach { manager.updateAppWidget(it, views) }
        wakeAtNext(c)
    }

    override fun onReceive(c: Context, intent: Intent) {
        when (intent.action) {
            TAP -> intent.getStringExtra("id")?.let { WidgetData.tap(c, it); refreshAll(c) }
            REFRESH -> refreshAll(c)
            else -> super.onReceive(c, intent)
        }
    }

    companion object {
        private const val TAP = "com.habiburrahmanovie.sunnahamol.TAP"
        private const val REFRESH = "com.habiburrahmanovie.sunnahamol.REFRESH"
        private const val FLAGS = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE

        fun refreshAll(c: Context) {
            val m = AppWidgetManager.getInstance(c)
            for ((type, wide) in listOf(SmallWidget::class.java to false, WideWidget::class.java to true)) {
                val ids = m.getAppWidgetIds(ComponentName(c, type))
                if (ids.isNotEmpty()) m.updateAppWidget(ids, views(c, wide))
            }
            wakeAtNext(c)
        }

        /** The word in the language of the app, or of the phone before the app has written. */
        private fun word(c: Context, data: JSONObject?, key: String, fallback: Int): String =
            data?.optJSONObject("words")?.optString(key)?.takeIf { it.isNotEmpty() }
                ?: c.getString(fallback)

        private fun next(data: JSONObject?): JSONObject? {
            val list = data?.optJSONArray("events") ?: return null
            val now = System.currentTimeMillis()
            for (i in 0 until list.length()) {
                val e = list.getJSONObject(i)
                if (e.getLong("at") > now) return e
            }
            return null
        }

        /** The line of this moment, and when it changes next. */
        private fun nowLine(data: JSONObject?): Pair<JSONObject?, Long?> {
            val list = data?.optJSONArray("now") ?: return null to null
            val now = System.currentTimeMillis()
            var line: JSONObject? = null
            for (i in 0 until list.length()) {
                val e = list.getJSONObject(i)
                if (e.getLong("from") > now) return line to e.getLong("from")
                line = e
            }
            return line to null
        }

        /** The countdown runs by itself; only the words need a wake-up. */
        private fun wakeAtNext(c: Context) {
            val m = AppWidgetManager.getInstance(c)
            val used = listOf(SmallWidget::class.java, WideWidget::class.java)
                .any { m.getAppWidgetIds(ComponentName(c, it)).isNotEmpty() }
            val data = WidgetData.load(c)
            val event = next(data)?.getLong("at") ?: return
            val at = minOf(event, nowLine(data).second ?: event)
            if (!used) return
            val alarms = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = PendingIntent.getBroadcast(
                c, 1, Intent(c, SmallWidget::class.java).setAction(REFRESH), FLAGS
            )
            val exact = Build.VERSION.SDK_INT < 31 || alarms.canScheduleExactAlarms()
            if (exact) alarms.setExact(AlarmManager.RTC, at + 500, intent)
            else alarms.set(AlarmManager.RTC, at + 500, intent)
        }

        fun views(c: Context, wide: Boolean): RemoteViews {
            val data = WidgetData.load(c)
            val event = next(data)
            val day = event?.optBoolean("light") ?: false
            val v = RemoteViews(
                c.packageName,
                when {
                    wide && day -> R.layout.widget_wide_day
                    wide -> R.layout.widget_wide_night
                    day -> R.layout.widget_small_day
                    else -> R.layout.widget_small_night
                }
            )
            val open = c.packageManager.getLaunchIntentForPackage(c.packageName)
            v.setOnClickPendingIntent(R.id.root, PendingIntent.getActivity(c, 0, open, FLAGS))
            if (event == null) {
                v.setTextViewText(R.id.lead, word(c, data, "open", R.string.widget_open))
                v.setTextViewText(R.id.next, word(c, data, "fill", R.string.widget_fill))
                v.setViewVisibility(R.id.left, View.GONE)
            } else {
                v.setTextViewText(R.id.lead, if (wide) event.getString("hijri") else event.getString("lead"))
                v.setTextViewText(R.id.next, event.getString("name"))
                v.setViewVisibility(R.id.left, View.VISIBLE)
                v.setChronometerCountDown(R.id.left, true)
                val left = event.getLong("at") - System.currentTimeMillis()
                v.setChronometer(R.id.left, SystemClock.elapsedRealtime() + left, null, true)
            }
            val line = nowLine(data).first
            if (line == null) {
                v.setViewVisibility(R.id.now, View.GONE)
            } else {
                val words = line.getString("line")
                v.setViewVisibility(R.id.now, View.VISIBLE)
                v.setTextViewText(
                    R.id.now,
                    if (wide) "$words · ${line.getString("extra")}" else words
                )
            }
            if (wide) stars(c, v, data, day)
            return v
        }

        private fun stars(c: Context, v: RemoteViews, data: JSONObject?, day: Boolean) {
            val list = data?.optJSONArray("amols")
            val over = System.currentTimeMillis() >= (data?.optLong("ends") ?: 0L)
            val rows = listOf(
                Triple(R.id.row1, R.id.star1, R.id.name1),
                Triple(R.id.row2, R.id.star2, R.id.name2),
                Triple(R.id.row3, R.id.star3, R.id.name3),
            )
            rows.forEachIndexed { i, (row, star, name) ->
                if (list == null || i >= list.length()) {
                    v.setViewVisibility(row, View.INVISIBLE)
                    return@forEachIndexed
                }
                val a = list.getJSONObject(i)
                val done = a.getBoolean("done") && !over
                v.setViewVisibility(row, View.VISIBLE)
                v.setTextViewText(name, a.getString("title"))
                v.setImageViewResource(
                    star,
                    if (done) R.drawable.star_done else if (day) R.drawable.star_day else R.drawable.star_night
                )
                val mark = word(c, data, "mark", R.string.widget_mark)
                v.setContentDescription(star, mark.replace("%s", a.getString("title")))
                val tap = Intent(c, WideWidget::class.java).setAction(TAP).putExtra("id", a.getString("id"))
                v.setOnClickPendingIntent(star, PendingIntent.getBroadcast(c, 10 + i, tap, FLAGS))
            }
        }
    }
}

class SmallWidget : SunnahWidget(wide = false)

class WideWidget : SunnahWidget(wide = true)
