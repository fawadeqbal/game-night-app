package dev.fawadiqbal.game_night

import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import io.flutter.plugin.common.MethodChannel

/** What the player allows one part of the app, in the words of `NearbyAccess`. */
class PhoneAccess(
    private val activity: Activity,
    name: String,
    private val request: Int,
    private val needed: Array<String>,
    private val isPossible: () -> Boolean,
    private val isSwitchedOn: () -> Boolean,
) {
    private val asked = activity.getSharedPreferences(name, Context.MODE_PRIVATE)
    private var waiting: MethodChannel.Result? = null

    fun now(): String {
        if (!isPossible()) return "missing"
        val missing =
            needed.filter {
                activity.checkSelfPermission(it) != PackageManager.PERMISSION_GRANTED
            }
        return when {
            missing.isEmpty() -> if (isSwitchedOn()) "ready" else "off"
            // Android doesn't ask again after the second no.
            asked.getBoolean(ASKED, false) &&
                missing.none(activity::shouldShowRequestPermissionRationale) -> "refused"
            else -> "mustAsk"
        }
    }

    fun ask(result: MethodChannel.Result) {
        val now = now()
        if (now != "mustAsk" || waiting != null) {
            result.success(now)
            return
        }
        waiting = result
        activity.requestPermissions(needed, request)
    }

    fun onAnswer(request: Int) {
        if (request != this.request) return
        asked.edit().putBoolean(ASKED, true).apply()
        waiting?.success(now())
        waiting = null
    }

    private companion object {
        const val ASKED = "asked"
    }
}
