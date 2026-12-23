package dev.fawadiqbal.game_night

import android.content.Context
import android.content.pm.PackageManager
import com.google.android.gms.tasks.Tasks
import com.google.firebase.messaging.FirebaseMessaging
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.TimeUnit
import java.util.concurrent.TimeoutException

/**
 * Registers this phone for notifications and answers with its Firebase token.
 *
 * Not with `register()` and the installation id, which are meant to replace the token: with a wrong
 * API key, as in version 1.7.1, that never answers, and the token says why. The plugin doesn't.
 */
class Alerts(private val context: Context, messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "game_night/alerts")

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "register") return result.notImplemented()
        try {
            @Suppress("DEPRECATION")
            val token = FirebaseMessaging.getInstance().token
            Tasks.withTimeout(token, PATIENCE, TimeUnit.SECONDS).addOnCompleteListener { done ->
                if (done.isSuccessful) result.success(done.result) else result.refuse("token", done.exception)
            }
        } catch (error: RuntimeException) {
            result.refuse("start", error)
        }
    }

    fun stop() = channel.setMethodCallHandler(null)

    /** The last part is if it got no answer. Trying again then only waits for the same thing. */
    private fun MethodChannel.Result.refuse(step: String, cause: Throwable?) {
        val isStuck = cause is TimeoutException
        val reason = if (isStuck) "no answer" else reasonOf(cause)
        error(step, "$reason, Play services ${playServices()}", isStuck)
    }

    /** The deepest one says what went wrong. Those above it only say that something did. */
    private fun reasonOf(error: Throwable?): String =
        generateSequence(error) { it.cause }.take(DEEPEST).mapNotNull { it.message }.lastOrNull() ?: "unknown"

    private fun playServices(): String = try {
        context.packageManager.getPackageInfo("com.google.android.gms", 0).versionName ?: "unknown"
    } catch (_: PackageManager.NameNotFoundException) {
        "missing"
    }

    private companion object {
        const val DEEPEST = 6
        const val PATIENCE = 30L
    }
}
