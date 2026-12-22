package dev.fawadiqbal.game_night

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.os.SystemClock
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import kotlin.math.min
import kotlin.math.roundToInt

/** How large a widget is on a phone held upright, in dp. */
class WidgetSize(val width: Double, val height: Double) {
    companion object {
        fun of(context: Context, manager: AppWidgetManager, id: Int): WidgetSize {
            val given = manager.getAppWidgetOptions(id)
            val width = given.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
            val height = given.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
            if (width > 0 && height > 0) return WidgetSize(width.toDouble(), height.toDouble())
            // A few home screens don't say. The provider's own numbers are in pixels.
            val info = manager.getAppWidgetInfo(id) ?: return WidgetSize(USUAL, USUAL)
            val density = context.resources.displayMetrics.density.toDouble()
            return WidgetSize(info.minWidth / density, info.minHeight / density)
        }

        private const val USUAL = 160.0
    }
}

/** A widget of one [kind], as `HomeWidgetKind` in the app calls it. */
abstract class HomeWidget(val kind: String) : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { draw(context, manager, it) }
    }

    /** The old picture fits in until the app draws one for the new size. */
    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: Bundle) {
        draw(context, manager, id)
    }

    override fun onDeleted(context: Context, ids: IntArray) {
        ids.forEach {
            WidgetPictures(context).remove(it)
            context.getSystemService(AlarmManager::class.java)?.cancel(again(context, javaClass, it))
        }
    }

    companion object {
        private const val SITE = "https://play.fawadiqbal.dev"

        /** The height of the clock's figures in its place. */
        private const val CLOCK = .82

        private val LINKS = listOf(
            R.id.widget_link_0_room to R.id.widget_link_0,
            R.id.widget_link_1_room to R.id.widget_link_1,
            R.id.widget_link_2_room to R.id.widget_link_2,
            R.id.widget_link_3_room to R.id.widget_link_3,
            R.id.widget_link_4_room to R.id.widget_link_4,
        )

        /** Puts what is on now on the home screen, and comes back when that changes. */
        fun draw(context: Context, manager: AppWidgetManager, id: Int) {
            val now = System.currentTimeMillis()
            val pictures = WidgetPictures(context).of(id)
            val picture = pictures.lastOrNull { it.from <= now }
            manager.updateAppWidget(id, picture?.let { views(context, manager, id, it, now) } ?: start(context))
            val next = pictures.firstOrNull { it.from > now } ?: return
            val provider = manager.getAppWidgetInfo(id)?.provider ?: return
            // Not to the second, so it needs no permission. A sleeping phone isn't woken for it.
            context.getSystemService(AlarmManager::class.java)?.setAndAllowWhileIdle(
                AlarmManager.RTC,
                next.from,
                again(context, Class.forName(provider.className), id),
            )
        }

        private fun again(context: Context, provider: Class<*>, id: Int): PendingIntent = PendingIntent.getBroadcast(
            context,
            id,
            Intent(context, provider)
                .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, intArrayOf(id)),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        /** Opens the app at [location]. */
        private fun open(context: Context, location: String): PendingIntent = PendingIntent.getActivity(
            context,
            0,
            Intent(Intent.ACTION_VIEW, Uri.parse(SITE + location), context, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        private fun start(context: Context) = RemoteViews(context.packageName, R.layout.home_widget_start).apply {
            setOnClickPendingIntent(android.R.id.background, open(context, "/"))
        }

        private fun hide(views: RemoteViews, id: Int) = views.setViewVisibility(id, View.GONE)

        private fun views(
            context: Context,
            manager: AppWidgetManager,
            id: Int,
            picture: WidgetPicture,
            now: Long,
        ): RemoteViews? {
            val light = picture.light ?: return null
            val views = RemoteViews(context.packageName, R.layout.home_widget)
            // The phone shows one of them, by whether it is in dark mode.
            views.setImageViewBitmap(R.id.widget_light, light)
            views.setImageViewBitmap(R.id.widget_dark, picture.dark ?: light)
            views.setContentDescription(android.R.id.background, picture.says)
            views.setOnClickPendingIntent(android.R.id.background, open(context, picture.location))

            val size = WidgetSize.of(context, manager, id)
            val density = context.resources.displayMetrics.density
            val fit = Fit(size.width * density, size.height * density, light.width, light.height)
            // What was on show before stays as it was, unless told otherwise.
            LINKS.forEachIndexed { at, (room, link) ->
                val (place, location) = picture.links.getOrNull(at) ?: return@forEachIndexed hide(views, room)
                fit.put(views, room, place)
                views.setOnClickPendingIntent(link, open(context, location))
            }
            val clock = picture.clock?.takeIf { (_, until) -> until > now } ?: return views.also {
                hide(it, R.id.widget_clock_room)
            }
            fit.put(views, R.id.widget_clock_room, clock.first)
            for (side in listOf(R.id.widget_clock, R.id.widget_clock_right)) {
                if (picture.isRtl != (side == R.id.widget_clock_right)) {
                    hide(views, side)
                    continue
                }
                views.setViewVisibility(side, View.VISIBLE)
                views.setTextViewTextSize(
                    side,
                    TypedValue.COMPLEX_UNIT_PX,
                    (fit.height * clock.first.height * CLOCK).toFloat(),
                )
                views.setChronometerCountDown(side, true)
                views.setChronometer(side, SystemClock.elapsedRealtime() + clock.second - now, null, true)
            }
            return views
        }
    }

    /** Where a picture lies in a widget: as large as it goes, in the middle. All in pixels. */
    private class Fit(private val roomWidth: Double, private val roomHeight: Double, width: Int, height: Int) {
        private val scale = min(roomWidth / width, roomHeight / height)
        private val width = width * scale
        val height = height * scale

        /** Views in a widget can't be moved, but they can have room around them. */
        fun put(views: RemoteViews, id: Int, place: WidgetPlace) {
            val left = (roomWidth - width) / 2 + place.left * width
            val top = (roomHeight - height) / 2 + place.top * height
            views.setViewPadding(
                id,
                left.roundToInt(),
                top.roundToInt(),
                (roomWidth - left - place.width * width).roundToInt(),
                (roomHeight - top - place.height * height).roundToInt(),
            )
            views.setViewVisibility(id, View.VISIBLE)
        }
    }
}
