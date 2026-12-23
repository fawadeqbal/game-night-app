package dev.fawadiqbal.game_night

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var radio: NearbyRadio? = null
    private var close: CloseRadio? = null
    private var wifi: WifiRoute? = null
    private var sounds: Sounds? = null
    private var scanner: CodeScanner? = null
    private var widgets: HomeWidgets? = null
    private var alerts: Alerts? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        useSmoothestScreen()
        nameNotifications()
    }

    /** What the phone's settings call them. Made again at each start, for another language. */
    private fun nameNotifications() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val game = NotificationChannel("game", getString(R.string.channel_game), NotificationManager.IMPORTANCE_HIGH)
        getSystemService(NotificationManager::class.java).createNotificationChannel(game)
    }

    /** Some phones keep apps at 60 pictures a second on a screen that can show 90 or 120, unless asked. */
    private fun useSmoothestScreen() {
        @Suppress("DEPRECATION")
        val screen = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) display else windowManager.defaultDisplay
        val now = screen?.mode ?: return
        val best = screen.supportedModes
            .filter { it.physicalWidth == now.physicalWidth && it.physicalHeight == now.physicalHeight }
            .maxByOrNull { it.refreshRate } ?: return
        window.attributes = window.attributes.apply { preferredDisplayModeId = best.modeId }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        radio = NearbyRadio(this, flutterEngine.dartExecutor.binaryMessenger)
        close = CloseRadio(this, flutterEngine.dartExecutor.binaryMessenger)
        wifi = WifiRoute(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        scanner = CodeScanner(this, flutterEngine.dartExecutor.binaryMessenger)
        sounds = Sounds(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        widgets = HomeWidgets(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        alerts = Alerts(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        radio?.stop()
        radio = null
        close?.stop()
        close = null
        wifi?.stop()
        wifi = null
        sounds?.stop()
        sounds = null
        scanner?.stop()
        scanner = null
        widgets?.stop()
        widgets = null
        alerts?.stop()
        alerts = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        radio?.access?.onAnswer(requestCode)
        close?.access?.onAnswer(requestCode)
    }
}
