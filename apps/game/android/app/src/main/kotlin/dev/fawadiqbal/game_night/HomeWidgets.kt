package dev.fawadiqbal.game_night

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import java.util.concurrent.Executors
import org.json.JSONException

/**
 * The widgets on the home screen, for `phone_home_widgets.dart`. The app draws each as a few
 * pictures, one for each time it changes by itself, and [HomeWidget] shows the one that is on.
 */
class HomeWidgets(private val context: Context, messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "game_night/widgets")
    private val manager: AppWidgetManager? = AppWidgetManager.getInstance(context)
    private val pictures = WidgetPictures(context)
    private val work = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "placed" -> answer(result) { placed() }
            "show" -> answer(result) {
                show(call)
                null
            }
            else -> result.notImplemented()
        }
    }

    /** Files and pictures, away from what draws the app. */
    private fun answer(result: MethodChannel.Result, ask: () -> Any?) {
        work.execute {
            try {
                val found = ask()
                main.post { result.success(found) }
            } catch (error: IOException) {
                main.post { result.error("files", error.message, null) }
            } catch (error: JSONException) {
                main.post { result.error("pictures", error.message, null) }
            }
        }
    }

    private fun placed(): List<Map<String, Any>> {
        val manager = manager ?: return emptyList()
        val found = manager.installedProviders
            .filter { it.provider.packageName == context.packageName }
            .flatMap { info ->
                val kind = kindOf(info.provider) ?: return@flatMap emptyList()
                manager.getAppWidgetIds(info.provider).map { id ->
                    val size = WidgetSize.of(context, manager, id)
                    mapOf(
                        "key" to "$id",
                        "kind" to kind,
                        "width" to size.width,
                        "height" to size.height,
                        "scale" to context.resources.displayMetrics.density.toDouble(),
                        "rounded" to true,
                        "plain" to false,
                        "sign" to pictures.signOf(id),
                    )
                }
            }
        pictures.keepOnly(found.map { it.getValue("key").toString() }.toSet())
        return found
    }

    private fun show(call: MethodCall) {
        val id = call.argument<String>("key")?.toIntOrNull() ?: return
        val given = call.argument<List<Map<String, Any?>>>("pictures") ?: return
        pictures.save(id, call.argument<String>("sign").orEmpty(), given)
        manager?.let { HomeWidget.draw(context, it, id) }
    }

    fun stop() {
        channel.setMethodCallHandler(null)
        work.shutdown()
    }

    private companion object {
        fun kindOf(provider: ComponentName): String? = try {
            (Class.forName(provider.className).getDeclaredConstructor().newInstance() as? HomeWidget)?.kind
        } catch (_: ReflectiveOperationException) {
            null
        }
    }
}
