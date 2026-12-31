package com.habiburrahmanovie.sunnahamol

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

/** What the app last told the widgets, and the stars tapped since. */
object WidgetData {
    private fun prefs(c: Context) = c.getSharedPreferences("sunnah_widget", Context.MODE_PRIVATE)

    fun save(c: Context, json: String) = prefs(c).edit().putString("data", json).apply()

    fun load(c: Context): JSONObject? = try {
        prefs(c).getString("data", null)?.let { JSONObject(it) }
    } catch (e: Exception) {
        null
    }

    /** Flips a star here at once; the app writes it down when it next opens. */
    fun tap(c: Context, id: String) {
        val data = load(c) ?: return
        val now = System.currentTimeMillis()
        // After Fajr these stars belong to a day that is over.
        if (now >= data.optLong("ends")) return
        val list = data.getJSONArray("amols")
        for (i in 0 until list.length()) {
            val a = list.getJSONObject(i)
            if (a.getString("id") == id) a.put("done", !a.getBoolean("done"))
        }
        val taps = JSONArray(prefs(c).getString("taps", "[]"))
        taps.put(JSONObject().put("day", data.getString("day")).put("id", id))
        prefs(c).edit().putString("data", data.toString()).putString("taps", taps.toString()).commit()
    }

    fun takeTaps(c: Context): String {
        val taps = prefs(c).getString("taps", "[]")!!
        prefs(c).edit().remove("taps").commit()
        return taps
    }
}
