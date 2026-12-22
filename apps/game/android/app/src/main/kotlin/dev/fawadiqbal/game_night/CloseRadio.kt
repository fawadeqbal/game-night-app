package dev.fawadiqbal.game_night

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothGatt
import android.bluetooth.BluetoothGattCallback
import android.bluetooth.BluetoothGattCharacteristic
import android.bluetooth.BluetoothGattServer
import android.bluetooth.BluetoothGattServerCallback
import android.bluetooth.BluetoothGattService
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothProfile
import android.bluetooth.BluetoothStatusCodes
import android.bluetooth.le.AdvertiseCallback
import android.bluetooth.le.AdvertiseData
import android.bluetooth.le.AdvertiseSettings
import android.bluetooth.le.ScanCallback
import android.bluetooth.le.ScanFilter
import android.bluetooth.le.ScanResult
import android.bluetooth.le.ScanSettings
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.location.LocationManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.ParcelUuid
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.UUID
import kotlin.math.abs

/**
 * Bluetooth for `phone_close_radio.dart`: this phone shows a code, sees the
 * codes of others and how strong they are, and hands them a few bytes. It also
 * feels when the phone is knocked.
 *
 * It decides nothing. `CloseRadio.swift` does the same on an iPhone, and the
 * two understand each other: an iPhone can only show its code as a name.
 */
@SuppressLint("MissingPermission") // Dart starts it only when access() is ready.
class CloseRadio(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
    private val calls = MethodChannel(messenger, "game_night/close_radio")
    private val events = EventChannel(messenger, "game_night/close_radio/events")
    private val manager = activity.getSystemService(BluetoothManager::class.java)
    private val main = Handler(Looper.getMainLooper())
    private val motion = activity.getSystemService(SensorManager::class.java)
    private var sink: EventChannel.EventSink? = null

    private var server: BluetoothGattServer? = null
    private var showing: AdvertiseCallback? = null
    private var isLooking = false
    private val knocks = Knocks { tell("what" to "knocked") }
    private val phones = mutableMapOf<String, BluetoothDevice>()
    private val links = mutableMapOf<String, Link>()

    init {
        calls.setMethodCallHandler(this)
        events.setStreamHandler(this)
    }

    fun stop() {
        calls.setMethodCallHandler(null)
        events.setStreamHandler(null)
        sink = null
        rest()
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
    }

    override fun onCancel(arguments: Any?) {
        sink = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val code = call.argument<String>("code").orEmpty()
        when (call.method) {
            "access" -> result.success(access.now())
            "askAccess" -> access.ask(result)
            "start" ->
                try {
                    start(code, result)
                } catch (error: RuntimeException) {
                    // Bluetooth was switched off, or not allowed any more.
                    result.error("close", error.message, null)
                }
            "stop" -> {
                rest()
                result.success(null)
            }
            "say" -> {
                val phone = phones[code]
                if (phone == null) {
                    result.error("close", "not seen", null)
                } else {
                    val bytes = call.argument<ByteArray>("bytes") ?: ByteArray(0)
                    links.getOrPut(code) { Link(code, phone) }.say(bytes, result)
                }
            }
            else -> result.notImplemented()
        }
    }

    // What the player allows.

    private val needed: Array<String> =
        when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S ->
                arrayOf(
                    Manifest.permission.BLUETOOTH_ADVERTISE,
                    Manifest.permission.BLUETOOTH_CONNECT,
                    Manifest.permission.BLUETOOTH_SCAN,
                )
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q ->
                arrayOf(Manifest.permission.ACCESS_FINE_LOCATION)
            else -> arrayOf(Manifest.permission.ACCESS_COARSE_LOCATION)
        }

    val access = PhoneAccess(activity, "close_radio", 4782, needed, ::isPossible, ::isSwitchedOn)

    private fun isPossible(): Boolean {
        val bluetooth = manager?.adapter ?: return false
        return activity.packageManager.hasSystemFeature(PackageManager.FEATURE_BLUETOOTH_LE) &&
            // Only known while Bluetooth is on.
            (!bluetooth.isEnabled || bluetooth.isMultipleAdvertisementSupported)
    }

    /** Before Android 12 looking for Bluetooth counts as location. */
    private fun isSwitchedOn(): Boolean {
        val hasLocation =
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S ||
                Build.VERSION.SDK_INT < Build.VERSION_CODES.P ||
                activity.getSystemService(LocationManager::class.java)?.isLocationEnabled == true
        return manager?.adapter?.isEnabled == true && hasLocation
    }

    // Showing and looking.

    private fun start(code: String, result: MethodChannel.Result) {
        val bluetooth = manager.adapter
        if (server == null) {
            server = manager.openGattServer(activity.applicationContext, visitors)?.apply {
                val door =
                    BluetoothGattCharacteristic(
                        DOOR,
                        BluetoothGattCharacteristic.PROPERTY_WRITE,
                        BluetoothGattCharacteristic.PERMISSION_WRITE,
                    )
                val service =
                    BluetoothGattService(SERVICE, BluetoothGattService.SERVICE_TYPE_PRIMARY)
                service.addCharacteristic(door)
                addService(service)
            }
        }
        if (!isLooking) {
            val filter = ScanFilter.Builder().setServiceUuid(ParcelUuid(SERVICE)).build()
            val settings =
                ScanSettings.Builder().setScanMode(ScanSettings.SCAN_MODE_LOW_LATENCY).build()
            bluetooth.bluetoothLeScanner.startScan(listOf(filter), settings, seen)
            isLooking = true
            motion?.let { it.registerListener(knocks, it.getDefaultSensor(Sensor.TYPE_ACCELEROMETER), EVERY) }
        }
        showing?.let { bluetooth.bluetoothLeAdvertiser.stopAdvertising(it) }
        val shown =
            object : AdvertiseCallback() {
                override fun onStartSuccess(settings: AdvertiseSettings) {
                    main.post { result.success(null) }
                }

                override fun onStartFailure(error: Int) {
                    main.post { result.error("close", "advertising: $error", null) }
                }
            }
        showing = shown
        bluetooth.bluetoothLeAdvertiser.startAdvertising(
            AdvertiseSettings.Builder()
                .setAdvertiseMode(AdvertiseSettings.ADVERTISE_MODE_LOW_LATENCY)
                .setTxPowerLevel(AdvertiseSettings.ADVERTISE_TX_POWER_MEDIUM)
                .setConnectable(true)
                .build(),
            AdvertiseData.Builder().addServiceUuid(ParcelUuid(SERVICE)).build(),
            // The id fills the first half, so the code goes into the second.
            AdvertiseData.Builder().addServiceData(ParcelUuid(SERVICE), code.toByteArray()).build(),
            shown,
        )
    }

    private fun rest() {
        motion?.unregisterListener(knocks)
        links.values.toList().forEach(Link::close)
        links.clear()
        phones.clear()
        try {
            val bluetooth = manager?.adapter
            showing?.let { bluetooth?.bluetoothLeAdvertiser?.stopAdvertising(it) }
            if (isLooking) bluetooth?.bluetoothLeScanner?.stopScan(seen)
            server?.close()
        } catch (_: RuntimeException) {
            // Switched off or not allowed any more, so nothing is running.
        }
        showing = null
        isLooking = false
        server = null
    }

    private val seen =
        object : ScanCallback() {
            override fun onScanResult(type: Int, found: ScanResult) {
                val record = found.scanRecord ?: return
                val code =
                    record.getServiceData(ParcelUuid(SERVICE))?.let { String(it) }
                        ?: record.deviceName
                        ?: return
                main.post {
                    if (!isLooking) return@post
                    phones[code] = found.device
                    tell("what" to "seen", "code" to code, "strength" to found.rssi)
                }
            }
        }

    // What others hand to this phone.

    private val visitors =
        object : BluetoothGattServerCallback() {
            override fun onCharacteristicWriteRequest(
                phone: BluetoothDevice,
                request: Int,
                door: BluetoothGattCharacteristic,
                isInParts: Boolean,
                mustAnswer: Boolean,
                offset: Int,
                bytes: ByteArray,
            ) {
                val isGood = !isInParts && offset == 0
                val answer =
                    if (isGood) BluetoothGatt.GATT_SUCCESS else BluetoothGatt.GATT_REQUEST_NOT_SUPPORTED
                main.post {
                    if (mustAnswer) server?.sendResponse(phone, request, answer, 0, null)
                    if (isGood) tell("what" to "heard", "bytes" to bytes)
                }
            }
        }

    /** The way to another phone. Opens with the first bytes and stays. */
    private inner class Link(
        private val code: String,
        private val phone: BluetoothDevice,
    ) : BluetoothGattCallback() {
        private var gatt: BluetoothGatt? = null
        private var door: BluetoothGattCharacteristic? = null
        private var bytes = ByteArray(0)
        private var waiting: MethodChannel.Result? = null
        private val tooLate = Runnable { fail("no answer") }

        /** One at a time. Dart waits for the answer. */
        fun say(bytes: ByteArray, result: MethodChannel.Result) {
            if (waiting != null) {
                result.error("close", "busy", null)
                return
            }
            this.bytes = bytes
            waiting = result
            main.postDelayed(tooLate, PATIENCE)
            if (door != null) {
                write()
            } else {
                gatt =
                    phone.connectGatt(
                        activity.applicationContext,
                        false,
                        this,
                        BluetoothDevice.TRANSPORT_LE,
                    )
            }
        }

        private fun write() {
            val gatt = gatt ?: return
            val door = door ?: return
            val isSent =
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    gatt.writeCharacteristic(
                        door,
                        bytes,
                        BluetoothGattCharacteristic.WRITE_TYPE_DEFAULT,
                    ) == BluetoothStatusCodes.SUCCESS
                } else {
                    @Suppress("DEPRECATION")
                    door.value = bytes
                    @Suppress("DEPRECATION")
                    gatt.writeCharacteristic(door)
                }
            if (!isSent) fail("not sent")
        }

        override fun onConnectionStateChange(gatt: BluetoothGatt, status: Int, state: Int) {
            main.post {
                when (state) {
                    BluetoothProfile.STATE_CONNECTED ->
                        if (!gatt.requestMtu(ROOM)) fail("no room")
                    BluetoothProfile.STATE_DISCONNECTED -> fail("closed: $status")
                }
            }
        }

        override fun onMtuChanged(gatt: BluetoothGatt, room: Int, status: Int) {
            main.post { if (door == null && !gatt.discoverServices()) fail("no services") }
        }

        override fun onServicesDiscovered(gatt: BluetoothGatt, status: Int) {
            main.post {
                door = gatt.getService(SERVICE)?.getCharacteristic(DOOR)
                if (door == null) fail("no door") else if (waiting != null) write()
            }
        }

        override fun onCharacteristicWrite(
            gatt: BluetoothGatt,
            door: BluetoothGattCharacteristic,
            status: Int,
        ) {
            main.post {
                if (status == BluetoothGatt.GATT_SUCCESS) {
                    main.removeCallbacks(tooLate)
                    waiting?.success(null)
                    waiting = null
                } else {
                    fail("refused: $status")
                }
            }
        }

        private fun fail(why: String) {
            if (links[code] === this) links.remove(code)
            close(why)
        }

        fun close(why: String = "stopped") {
            main.removeCallbacks(tooLate)
            waiting?.error("close", why, null)
            waiting = null
            door = null
            try {
                gatt?.close()
            } catch (_: RuntimeException) {
                // Not allowed any more. The connection is gone with it.
            }
            gatt = null
        }
    }

    private fun tell(vararg event: Pair<String, Any?>) {
        sink?.success(mapOf(*event))
    }

    private companion object {
        val SERVICE: UUID = UUID.fromString("ab748fc1-f215-4a3f-afc2-d79e97ad246b")
        val DOOR: UUID = UUID.fromString("dbb2e996-8b32-4124-847a-d2e24b70ab33")

        /** Enough for the most that Dart hands over at once, 150 bytes. */
        const val ROOM = 247
        const val PATIENCE = 6000L

        /** Microseconds between two looks at the motion sensor. */
        const val EVERY = 10_000
    }
}

/**
 * A knock is over in a moment: the push on the phone changes a lot from one
 * look to the next. Walking and turning a phone change it slowly.
 */
private class Knocks(private val onKnock: () -> Unit) : SensorEventListener {
    private val last = FloatArray(3)
    private var looks = 0
    private var restUntil = 0L

    override fun onSensorChanged(event: SensorEvent) {
        val jump = (0..2).maxOf { abs(event.values[it] - last[it]) }
        event.values.copyInto(last, endIndex = 3)
        // The first look has nothing before it.
        if (looks++ == 0 || jump < HARD || event.timestamp < restUntil) return
        restUntil = event.timestamp + REST
        onKnock()
    }

    override fun onAccuracyChanged(sensor: Sensor, accuracy: Int) = Unit

    private companion object {
        /** In m/s², 0.7 g. */
        const val HARD = 7f

        /** Nanoseconds. The same knock shakes the phone for a while. */
        const val REST = 700_000_000L
    }
}
