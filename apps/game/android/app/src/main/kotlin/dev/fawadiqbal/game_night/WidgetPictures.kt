package dev.fawadiqbal.game_night

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import java.io.File
import java.io.IOException
import org.json.JSONArray
import org.json.JSONException
import org.json.JSONObject

/** A part of a picture, as shares of its size. */
class WidgetPlace(json: JSONObject) {
    val left = json.getDouble("left")
    val top = json.getDouble("top")
    val width = json.getDouble("width")
    val height = json.getDouble("height")
}

/** What a widget shows from a time on, until the next one. */
class WidgetPicture(private val folder: File, private val json: JSONObject) {
    val from: Long = json.getLong("from")
    val says: String = json.getString("says")
    val location: String = json.getString("location")
    val isRtl: Boolean = json.optBoolean("rtl")

    /** Where the phone counts down itself, and to when. */
    val clock: Pair<WidgetPlace, Long>? = json.optJSONObject("clock")?.let { WidgetPlace(it) to it.getLong("until") }

    /** Parts that lead elsewhere in the app. */
    val links: List<Pair<WidgetPlace, String>> = json.optJSONArray("links").objects()
        .map { WidgetPlace(it) to it.getString("location") }

    val light: Bitmap? get() = read("light")

    /** Null when it is the same as [light]. */
    val dark: Bitmap? get() = read("dark")

    private fun read(name: String): Bitmap? =
        json.optString(name).takeIf { it.isNotEmpty() }?.let { BitmapFactory.decodeFile(File(folder, it).path) }
}

/** The pictures the app drew, by the number of the widget. Each has a folder with files in it. */
class WidgetPictures(context: Context) {
    private val root = File(context.filesDir, "home_widgets")

    private fun folder(id: Int) = File(root, "$id")

    private fun about(id: Int): JSONObject? = try {
        JSONObject(File(folder(id), ABOUT).readText())
    } catch (_: IOException) {
        null
    } catch (_: JSONException) {
        null
    }

    /** What the app gave with them, to know whether they are still right. */
    fun signOf(id: Int): String = about(id)?.optString("sign").orEmpty()

    /** In the order they come. */
    fun of(id: Int): List<WidgetPicture> = try {
        about(id)?.optJSONArray("pictures").objects().map { WidgetPicture(folder(id), it) }
    } catch (_: JSONException) {
        emptyList()
    }

    @Synchronized
    fun save(id: Int, sign: String, pictures: List<Map<String, Any?>>) {
        val next = File(root, "$id.new")
        next.deleteRecursively()
        if (!next.mkdirs()) throw IOException("No room for $next")
        val all = pictures.mapIndexed { at, picture ->
            // The pictures become files, and their names stay.
            JSONObject(
                picture.filterValues { it != null }.mapValues { (name, value) ->
                    if (value is ByteArray) "$name$at.png".also { File(next, it).writeBytes(value) } else value
                },
            )
        }
        File(next, ABOUT).writeText(JSONObject().put("sign", sign).put("pictures", JSONArray(all)).toString())
        remove(id)
        if (!next.renameTo(folder(id))) throw IOException("$next can't be moved")
    }

    fun remove(id: Int) {
        folder(id).deleteRecursively()
    }

    /** Those of widgets that were taken away go too. */
    fun keepOnly(keys: Set<String>) {
        root.listFiles()?.filter { it.name !in keys }?.forEach { it.deleteRecursively() }
    }

    private companion object {
        const val ABOUT = "about.json"
    }
}

private fun JSONArray?.objects(): List<JSONObject> = if (this == null) emptyList() else List(length()) { getJSONObject(it) }
