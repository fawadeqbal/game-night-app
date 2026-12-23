package dev.fawadiqbal.game_night

import com.google.android.gms.tasks.Task
import com.google.firebase.installations.FirebaseInstallations
import com.google.firebase.messaging.FirebaseMessaging
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Registers this phone for notifications and answers with its Firebase installation id.
 *
 * The plugin tells the id in an event that may never come, and leaves out why it failed.
 */
class Alerts(messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "game_night/alerts")

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "register") return result.notImplemented()
        try {
            FirebaseMessaging.getInstance().register().addOnCompleteListener { registered ->
                if (!registered.isSuccessful) return@addOnCompleteListener refuse(result, "register", registered)
                FirebaseInstallations.getInstance().id.addOnCompleteListener { found ->
                    if (found.isSuccessful) result.success(found.result) else refuse(result, "id", found)
                }
            }
        } catch (error: RuntimeException) {
            result.error("start", reasonOf(error), null)
        }
    }

    fun stop() = channel.setMethodCallHandler(null)

    private fun refuse(result: MethodChannel.Result, step: String, task: Task<*>) =
        result.error(step, reasonOf(task.exception), null)

    /** The deepest one says what went wrong. Those above it only say that something did. */
    private fun reasonOf(error: Throwable?): String =
        generateSequence(error) { it.cause }.take(DEEPEST).mapNotNull { it.message }.lastOrNull() ?: "unknown"

    private companion object {
        const val DEEPEST = 6
    }
}
