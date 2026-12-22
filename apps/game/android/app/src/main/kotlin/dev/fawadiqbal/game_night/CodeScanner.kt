package dev.fawadiqbal.game_night

import android.app.Activity
import com.google.mlkit.vision.barcode.common.Barcode
import com.google.mlkit.vision.codescanner.GmsBarcodeScannerOptions
import com.google.mlkit.vision.codescanner.GmsBarcodeScanning
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Reads a QR code for `phone_code_scanner.dart`. Google Play services show the
 * camera on a screen of their own, so the app needs no camera permission.
 */
class CodeScanner(activity: Activity, messenger: BinaryMessenger) {
    private val calls = MethodChannel(messenger, "game_night/code_scanner")
    private val options =
        GmsBarcodeScannerOptions.Builder().setBarcodeFormats(Barcode.FORMAT_QR_CODE).build()

    init {
        calls.setMethodCallHandler { call, result ->
            if (call.method != "scan") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            GmsBarcodeScanning.getClient(activity, options).startScan()
                .addOnSuccessListener { result.success(it.rawValue) }
                .addOnCanceledListener { result.success(null) }
                .addOnFailureListener { result.error("scan", it.message, null) }
        }
    }

    fun stop() = calls.setMethodCallHandler(null)
}
