package dev.fawadiqbal.game_night

import android.content.Context
import android.net.ConnectivityManager
import android.net.LinkProperties
import android.net.Network
import android.net.NetworkCapabilities
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.net.Inet4Address

/**
 * The Wi-Fi for `phone_local_network.dart`, also when Android prefers mobile
 * data. It does so when that Wi-Fi has no internet, as the hotspot of a friend
 * often hasn't, and then nothing on the Wi-Fi can be reached.
 */
class WifiRoute(
    context: Context,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {
    private val calls = MethodChannel(messenger, "game_night/wifi_route")
    private val networks = context.getSystemService(ConnectivityManager::class.java)

    init {
        calls.setMethodCallHandler(this)
    }

    fun stop() {
        calls.setMethodCallHandler(null)
        networks.bindProcessToNetwork(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "router" -> result.success(wifi()?.let(networks::getLinkProperties)?.let(::routerOf))
            "useWifi" -> {
                val wifi = wifi()
                if (wifi != null && wifi != networks.activeNetwork) {
                    networks.bindProcessToNetwork(wifi)
                }
                result.success(null)
            }
            "useAny" -> {
                networks.bindProcessToNetwork(null)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    @Suppress("DEPRECATION")
    private fun wifi(): Network? =
        networks.allNetworks.firstOrNull {
            networks
                .getNetworkCapabilities(it)
                ?.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) == true
        }

    private fun routerOf(wifi: LinkProperties): String? {
        val gateway =
            wifi.routes
                .firstOrNull { it.isDefaultRoute && it.gateway is Inet4Address }
                ?.gateway
        val server =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) wifi.dhcpServerAddress else null
        return (gateway ?: server)?.hostAddress
    }
}
