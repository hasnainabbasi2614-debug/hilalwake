package com.hilalwake.hilalwake

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.TimeZone

/// Device helpers for HilalWake: IANA time zone id and a one-time location
/// read (only when the user taps "Allow location"). No tracking.
class MainActivity : FlutterActivity() {
    private var pendingResult: MethodChannel.Result? = null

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

    private fun requestLocation(result: MethodChannel.Result) {
        val fine = ContextCompat.checkSelfPermission(
            this, Manifest.permission.ACCESS_FINE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        val coarse = ContextCompat.checkSelfPermission(
            this, Manifest.permission.ACCESS_COARSE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        if (fine || coarse) {
            result.success(lastKnownLocation())
        } else {
            pendingResult = result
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
            pendingResult?.success(if (granted) lastKnownLocation() else null)
            pendingResult = null
        }
    }

    @SuppressLint("MissingPermission")
    private fun lastKnownLocation(): Map<String, Double>? {
        return try {
            val manager = getSystemService(Context.LOCATION_SERVICE) as LocationManager
            var best: Location? = null
            for (provider in manager.getProviders(true)) {
                val loc = manager.getLastKnownLocation(provider) ?: continue
                if (best == null || loc.time > best.time) best = loc
            }
            best?.let { mapOf("lat" to it.latitude, "lng" to it.longitude) }
        } catch (e: Exception) {
            null
        }
    }
}
