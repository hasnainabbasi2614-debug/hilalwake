package com.hilalwake.hilalwake

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.TimeZone

/// Device helpers for HilalWake: IANA time zone id and a one-time location
/// read (only when the user taps "Allow location"). No tracking.
///
/// Location strategy: use the last-known fix when one exists; otherwise
/// actively request a fresh fix from the GPS/network providers with a
/// ~10 second timeout, then give up (null) so the UI can offer manual
/// city selection. The result is always completed exactly once.
class MainActivity : FlutterActivity() {
    private var pendingResult: MethodChannel.Result? = null
    private var locationListener: LocationListener? = null
    private val handler = Handler(Looper.getMainLooper())
    private var timeoutRunnable: Runnable? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hilalwake/device")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "timeZoneId" -> result.success(TimeZone.getDefault().id)
                    "requestLocation" -> requestLocation(result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun hasLocationPermission(): Boolean {
        val fine = ContextCompat.checkSelfPermission(
            this, Manifest.permission.ACCESS_FINE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        val coarse = ContextCompat.checkSelfPermission(
            this, Manifest.permission.ACCESS_COARSE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        return fine || coarse
    }

    private fun requestLocation(result: MethodChannel.Result) {
        // A previous request is still in flight; fail this one fast instead
        // of leaking the earlier result.
        if (pendingResult != null) {
            result.success(null)
            return
        }
        pendingResult = result
        if (hasLocationPermission()) {
            fetchLocation()
        } else {
            ActivityCompat.requestPermissions(
                this,
                arrayOf(
                    Manifest.permission.ACCESS_FINE_LOCATION,
                    Manifest.permission.ACCESS_COARSE_LOCATION
                ),
                4101
            )
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 4101) {
            val granted = grantResults.any { it == PackageManager.PERMISSION_GRANTED }
            if (granted) {
                fetchLocation()
            } else {
                completePending(null)
            }
        }
    }

    @SuppressLint("MissingPermission")
    private fun fetchLocation() {
        val manager = getSystemService(Context.LOCATION_SERVICE) as LocationManager

        // 1) Last-known fix from any enabled provider is good enough for
        //    prayer-time coordinates.
        var best: Location? = null
        try {
            for (provider in manager.getProviders(true)) {
                val loc = manager.getLastKnownLocation(provider) ?: continue
                if (best == null || loc.time > best.time) best = loc
            }
        } catch (e: Exception) {
            // fall through to active request
        }
        if (best != null) {
            completePending(mapOf("lat" to best.latitude, "lng" to best.longitude))
            return
        }

        // 2) No last-known fix (new phone / location was off): actively
        //    request one fresh fix, ~10s timeout.
        val providers = listOf(
            LocationManager.GPS_PROVIDER,
            LocationManager.NETWORK_PROVIDER,
            LocationManager.PASSIVE_PROVIDER
        ).filter { provider ->
            try {
                manager.isProviderEnabled(provider)
            } catch (e: Exception) {
                false
            }
        }
        if (providers.isEmpty()) {
            // Location services are off entirely.
            completePending(null)
            return
        }

        val listener = object : LocationListener {
            override fun onLocationChanged(location: Location) {
                completePending(
                    mapOf("lat" to location.latitude, "lng" to location.longitude)
                )
            }

            @Deprecated("Deprecated in Java")
            override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}

            override fun onProviderEnabled(provider: String) {}
            override fun onProviderDisabled(provider: String) {}
        }
        locationListener = listener
        try {
            for (provider in providers) {
                manager.requestLocationUpdates(provider, 0L, 0f, listener, Looper.getMainLooper())
            }
        } catch (e: Exception) {
            completePending(null)
            return
        }
        val timeout = Runnable { completePending(null) }
        timeoutRunnable = timeout
        handler.postDelayed(timeout, 10_000)
    }

    private fun completePending(value: Map<String, Double>?) {
        timeoutRunnable?.let { handler.removeCallbacks(it) }
        timeoutRunnable = null
        locationListener?.let { listener ->
            try {
                val manager =
                    getSystemService(Context.LOCATION_SERVICE) as LocationManager
                manager.removeUpdates(listener)
            } catch (e: Exception) {
                // ignore
            }
        }
        locationListener = null
        val result = pendingResult
        pendingResult = null
        result?.success(value)
    }

    override fun onDestroy() {
        // Never leave the Dart side hanging if the activity goes away.
        if (pendingResult != null) completePending(null)
        super.onDestroy()
    }
}
