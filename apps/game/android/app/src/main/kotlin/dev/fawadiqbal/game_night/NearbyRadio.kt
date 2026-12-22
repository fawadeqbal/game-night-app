package dev.fawadiqbal.game_night

import android.Manifest
import android.app.Activity
import android.bluetooth.BluetoothManager
import android.content.Context
import android.content.pm.PackageManager
import android.location.LocationManager
import android.os.Build
import com.google.android.gms.common.ConnectionResult
import com.google.android.gms.common.GoogleApiAvailability
import com.google.android.gms.nearby.Nearby
import com.google.android.gms.nearby.connection.AdvertisingOptions
import com.google.android.gms.nearby.connection.ConnectionInfo
import com.google.android.gms.nearby.connection.ConnectionLifecycleCallback
import com.google.android.gms.nearby.connection.ConnectionResolution
import com.google.android.gms.nearby.connection.ConnectionsClient
import com.google.android.gms.nearby.connection.DiscoveredEndpointInfo
import com.google.android.gms.nearby.connection.DiscoveryOptions
import com.google.android.gms.nearby.connection.EndpointDiscoveryCallback
import com.google.android.gms.nearby.connection.Payload
import com.google.android.gms.nearby.connection.PayloadCallback
import com.google.android.gms.nearby.connection.PayloadTransferUpdate
import com.google.android.gms.nearby.connection.Strategy
import com.google.android.gms.tasks.Task
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Nearby Connections for `phone_nearby_radio.dart`: phones that find and reach
 * each other over Bluetooth and Wi-Fi without any network.
 *
 * It passes things on and decides nothing. Who may come in is up to the host's
 * game, which asks for the code of the table.
 */
class NearbyRadio(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
    private val calls = MethodChannel(messenger, "game_night/nearby_radio")
    private val events = EventChannel(messenger, "game_night/nearby_radio/events")
    private val client: ConnectionsClient by lazy {
        Nearby.getConnectionsClient(activity.applicationContext)
    }
    private val asked = activity.getSharedPreferences("nearby_radio", Context.MODE_PRIVATE)
    private var sink: EventChannel.EventSink? = null
    private var waiting: MethodChannel.Result? = null

    /** The connections this phone asked for. The others came to it. */
    private val ours = mutableSetOf<String>()

    init {
        calls.setMethodCallHandler(this)
        events.setStreamHandler(this)
    }

    fun stop() {
        calls.setMethodCallHandler(null)
        events.setStreamHandler(null)
        sink = null
        if (hasServices()) client.stopAllEndpoints()
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
    }

    override fun onCancel(arguments: Any?) {
        sink = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val phone = call.argument<String>("phone").orEmpty()
        val name = call.argument<String>("name").orEmpty()
        when (call.method) {
            "access" -> result.success(access())
            "askAccess" -> askAccess(result)
            "show" -> {
                client.stopAdvertising()
                val options = AdvertisingOptions.Builder().setStrategy(STRATEGY).build()
                client.startAdvertising(name, SERVICE, connections, options).answer(result)
            }
            "stopShowing" -> {
                client.stopAdvertising()
                result.success(null)
            }
            "look" -> {
                client.stopDiscovery()
                val options = DiscoveryOptions.Builder().setStrategy(STRATEGY).build()
                client.startDiscovery(SERVICE, phones, options).answer(result)
            }
            "stopLooking" -> {
                client.stopDiscovery()
                result.success(null)
            }
            "connect" -> {
                ours.add(phone)
                client.requestConnection("guest", phone, connections)
                    .addOnFailureListener { ours.remove(phone) }
                    .answer(result)
            }
            "send" -> {
                val bytes = call.argument<ByteArray>("bytes") ?: ByteArray(0)
                client.sendPayload(phone, Payload.fromBytes(bytes)).answer(result)
            }
            "disconnect" -> {
                client.disconnectFromEndpoint(phone)
                // Google Play services say nothing when it was this phone.
                tell("closed", phone)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    // What the player allows.

    private val needed: Array<String> =
        when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU ->
                arrayOf(
                    Manifest.permission.BLUETOOTH_ADVERTISE,
                    Manifest.permission.BLUETOOTH_CONNECT,
                    Manifest.permission.BLUETOOTH_SCAN,
                    Manifest.permission.NEARBY_WIFI_DEVICES,
                )
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S ->
                arrayOf(
                    Manifest.permission.BLUETOOTH_ADVERTISE,
                    Manifest.permission.BLUETOOTH_CONNECT,
                    Manifest.permission.BLUETOOTH_SCAN,
                    Manifest.permission.ACCESS_COARSE_LOCATION,
                    Manifest.permission.ACCESS_FINE_LOCATION,
                )
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q ->
                arrayOf(Manifest.permission.ACCESS_FINE_LOCATION)
            else -> arrayOf(Manifest.permission.ACCESS_COARSE_LOCATION)
        }

    private fun hasServices() =
        GoogleApiAvailability.getInstance().isGooglePlayServicesAvailable(activity) ==
            ConnectionResult.SUCCESS

    private fun access(): String {
        if (!hasServices()) return "missing"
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

    /** Bluetooth, and before Android 13 location too, or nobody is found. */
    private fun isSwitchedOn(): Boolean {
        val bluetooth = activity.getSystemService(BluetoothManager::class.java)?.adapter
        val hasLocation =
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU ||
                Build.VERSION.SDK_INT < Build.VERSION_CODES.P ||
                activity.getSystemService(LocationManager::class.java)?.isLocationEnabled == true
        return bluetooth?.isEnabled == true && hasLocation
    }

    private fun askAccess(result: MethodChannel.Result) {
        val now = access()
        if (now != "mustAsk" || waiting != null) {
            result.success(now)
            return
        }
        waiting = result
        activity.requestPermissions(needed, REQUEST)
    }

    fun onAnswer(request: Int) {
        if (request != REQUEST) return
        asked.edit().putBoolean(ASKED, true).apply()
        waiting?.success(access())
        waiting = null
    }

    // What happens in the air.

    private val phones =
        object : EndpointDiscoveryCallback() {
            override fun onEndpointFound(phone: String, info: DiscoveredEndpointInfo) =
                tell("found", phone, "name" to info.endpointName)

            override fun onEndpointLost(phone: String) = tell("lost", phone)
        }

    private val connections =
        object : ConnectionLifecycleCallback() {
            override fun onConnectionInitiated(phone: String, info: ConnectionInfo) {
                client.acceptConnection(phone, payloads)
            }

            override fun onConnectionResult(phone: String, result: ConnectionResolution) {
                val isOurs = ours.remove(phone)
                if (result.status.isSuccess) {
                    tell("connected", phone, "cameToUs" to !isOurs)
                } else {
                    tell("closed", phone)
                }
            }

            override fun onDisconnected(phone: String) = tell("closed", phone)
        }

    private val payloads =
        object : PayloadCallback() {
            override fun onPayloadReceived(phone: String, payload: Payload) {
                val bytes = payload.asBytes() ?: return
                tell("heard", phone, "bytes" to bytes)
            }

            override fun onPayloadTransferUpdate(phone: String, update: PayloadTransferUpdate) = Unit
        }

    private fun tell(what: String, phone: String, vararg more: Pair<String, Any?>) {
        sink?.success(mapOf("what" to what, "phone" to phone, *more))
    }

    private fun Task<Void>.answer(result: MethodChannel.Result) {
        addOnSuccessListener { result.success(null) }
        addOnFailureListener { result.error("nearby", it.message, null) }
    }

    private companion object {
        /** One table, many guests. */
        val STRATEGY: Strategy = Strategy.P2P_STAR
        const val SERVICE = "dev.fawadiqbal.game_night"
        const val REQUEST = 4781
        const val ASKED = "asked"
    }
}
