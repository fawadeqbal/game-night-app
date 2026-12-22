package dev.fawadiqbal.game_night

import android.content.Context
import android.media.AudioAttributes
import android.media.SoundPool
import io.flutter.FlutterInjector
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.IOException

/**
 * Short sounds without a delay. They play over music from other apps and never stop it.
 */
class Sounds(private val context: Context, messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "game_night/sounds")
    private val pool = SoundPool.Builder()
        .setMaxStreams(MOST_AT_ONCE)
        .setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_GAME)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build(),
        )
        .build()
    private val ids = HashMap<String, Int>()
    private val ready = HashSet<Int>()

    /** Asked for before it was ready, and how loud. */
    private val waiting = HashMap<Int, Float>()

    init {
        pool.setOnLoadCompleteListener { _, id, status ->
            if (status == 0) {
                ready.add(id)
                waiting.remove(id)?.let { play(id, it) }
            }
        }
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "load" -> {
                call.arguments<List<String>>()?.forEach(::load)
                result.success(null)
            }
            "play" -> {
                val volume = (call.argument<Double>("volume") ?: 1.0).toFloat()
                ids[call.argument<String>("file")]?.let { id ->
                    if (id in ready) play(id, volume) else waiting[id] = volume
                }
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun load(file: String) {
        if (file in ids) return
        val key = FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(file)
        try {
            context.assets.openFd(key).use { ids[file] = pool.load(it, 1) }
        } catch (_: IOException) {
            // Then this one is silent.
        }
    }

    private fun play(id: Int, volume: Float) {
        pool.play(id, volume, volume, 1, 0, 1f)
    }

    fun stop() {
        channel.setMethodCallHandler(null)
        pool.release()
    }

    private companion object {
        const val MOST_AT_ONCE = 8
    }
}
