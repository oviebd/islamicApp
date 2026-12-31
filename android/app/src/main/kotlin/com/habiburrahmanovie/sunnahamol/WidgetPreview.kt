package com.habiburrahmanovie.sunnahamol

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.view.View
import android.widget.FrameLayout
import java.io.ByteArrayOutputStream

/** Draws a widget the way the home screen would. Debug builds only. */
object WidgetPreview {
    fun png(c: Context, name: String): ByteArray {
        val d = c.resources.displayMetrics.density
        val wide = name == "wide"
        val w = ((if (wide) 342 else 160) * d).toInt()
        val h = ((if (wide) 164 else 160) * d).toInt()
        val parent = FrameLayout(c)
        val view = SunnahWidget.views(c, wide).apply(c, parent)
        view.measure(
            View.MeasureSpec.makeMeasureSpec(w, View.MeasureSpec.EXACTLY),
            View.MeasureSpec.makeMeasureSpec(h, View.MeasureSpec.EXACTLY),
        )
        view.layout(0, 0, w, h)
        val bitmap = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        view.draw(Canvas(bitmap))
        return ByteArrayOutputStream().also { bitmap.compress(Bitmap.CompressFormat.PNG, 100, it) }.toByteArray()
    }
}
