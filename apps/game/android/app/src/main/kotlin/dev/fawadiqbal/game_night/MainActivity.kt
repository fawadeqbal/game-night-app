package dev.fawadiqbal.game_night

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var radio: NearbyRadio? = null
    private var wifi: WifiRoute? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        radio = NearbyRadio(this, flutterEngine.dartExecutor.binaryMessenger)
        wifi = WifiRoute(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        radio?.stop()
        radio = null
        wifi?.stop()
        wifi = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        radio?.onAnswer(requestCode)
    }
}
