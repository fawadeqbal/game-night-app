package dev.fawadiqbal.game_night

import android.content.Context
import android.content.pm.PackageManager
import com.google.android.gms.tasks.Task
import com.google.android.gms.tasks.Tasks
import com.google.firebase.installations.FirebaseInstallations
import com.google.firebase.messaging.FirebaseMessaging
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.TimeUnit
import java.util.concurrent.TimeoutException

/**
 * Registers this phone for notifications and answers with its Firebase installation id.
 *
 * The plugin tells the id in an event that may never come, and leaves out why it failed.
 *
 * `register()` gets the id and the pass for it by itself, but never answers when one of its steps
 * doesn't. So each is asked for first, on its own, and the one that fails is named.
 */
class Alerts(private val context: Context, messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "game_night/alerts")

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "register") return result.notImplemented()
        try {
            val phone = FirebaseInstallations.getInstance()
            result.after("id", phone.id) {
                result.after("pass", phone.getToken(false)) {
                    result.after("register", FirebaseMessaging.getInstance().register(), LONG) {
                        // Registering may have replaced it.
                        result.after("id again", phone.id) { id -> result.success(id) }
                    }
                }
            }
        } catch (error: RuntimeException) {
            result.refuse("start", error)
        }
    }

    fun stop() = channel.setMethodCallHandler(null)

    /** Goes on with [next] once [task] is done, or answers why it isn't. */
    private fun <T> MethodChannel.Result.after(step: String, task: Task<T>, seconds: Long = SHORT, next: (T) -> Unit) {
        Tasks.withTimeout(task, seconds, TimeUnit.SECONDS).addOnCompleteListener { done ->
            if (!done.isSuccessful) return@addOnCompleteListener refuse(step, done.exception)
            try {
                next(done.result)
            } catch (error: RuntimeException) {
                refuse(step, error)
            }
        }
    }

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
        const val SHORT = 15L
        const val LONG = 30L
    }
}
