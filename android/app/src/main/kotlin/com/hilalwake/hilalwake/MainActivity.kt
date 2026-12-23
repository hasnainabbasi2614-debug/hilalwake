package com.hilalwake.hilalwake

import android.Manifest
import android.annotation.SuppressLint
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.net.Uri
import android.os.Looper
import android.os.PowerManager
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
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
    private var azanPlayer: MediaPlayer? = null
    private var pendingResult: MethodChannel.Result? = null
    private var pendingFileResult: MethodChannel.Result? = null
    private var pendingSaveText: String? = null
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
                    "setBrightness" -> {
                        // Quran reading option: window brightness override.
                        // Null restores the system brightness.
                        val value = call.argument<Double>("value")
                        val params = window.attributes
                        params.screenBrightness = value?.toFloat()?.coerceIn(0.05f, 1.0f)
                            ?: android.view.WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE
                        window.attributes = params
                        result.success(null)
                    }
                    "playAzan" -> result.success(playAzan())
                    "stopAzan" -> {
                        stopAzan()
                        result.success(null)
                    }
                    "isAzanPlaying" -> result.success(azanPlayer?.isPlaying == true)
                    "updateWidget" -> {
                        @Suppress("UNCHECKED_CAST")
                        val data = call.arguments as? Map<String, String>
                        if (data != null) HilalWakeWidgetProvider.saveAndRefresh(this, data)
                        result.success(null)
                    }
                    "requestPinWidget" -> result.success(requestPinWidget())
                    "shareText" -> result.success(
                        shareText(
                            call.argument<String>("text"),
                            call.argument<String>("subject")
                        )
                    )
                    "saveBackupFile" -> saveBackupFile(
                        call.argument<String>("text"),
                        call.argument<String>("fileName"),
                        result
                    )
                    "openBackupFile" -> openBackupFile(result)
                    "isIgnoringBatteryOptimizations" ->
                        result.success(isIgnoringBatteryOptimizations())
                    "openBatterySettings" -> result.success(openBatterySettings())
                    "openExactAlarmSettings" ->
                        result.success(openExactAlarmSettings())
                    else -> result.notImplemented()
                }
            }
        // Qibla compass heading stream (degrees from north).
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "hilalwake/compass")
            .setStreamHandler(CompassStreamHandler(this))
    }


    /// Battery optimization haalat: true = app exempt hai, azan/alarm
    /// battery saver se rukne ka khatra kam hai.
    private fun isIgnoringBatteryOptimizations(): Boolean {
        return try {
            val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
            pm.isIgnoringBatteryOptimizations(packageName)
        } catch (e: Exception) {
            false
        }
    }

    /// Battery optimization ki system setting kholo taake user
    /// HilalWake ko "Don't optimize / Unrestricted" kar sake. Pehle
    /// seedhi battery list, na khule to app ki apni settings page.
    private fun openBatterySettings(): Boolean {
        val intents = listOf(
            Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS),
            Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.parse("package:$packageName")
            )
        )
        for (intent in intents) {
            try {
                startActivity(intent)
                return true
            } catch (e: Exception) {
                // agli koshish
            }
        }
        return false
    }

    /// Exact-alarm ijazat ki system setting kholo (Android 12+
    /// "Alarms & reminders"), taake azan bilkul waqt par baje.
    /// Pehle seedhi exact-alarm page is app ke liye, na khule to
    /// app ki apni settings page. Notifications plugin ka intent
    /// kuch phones par fail ho jata hai, ye us ka native fallback
    /// hai — fail ho to false, UI user ko saaf bata degi.
    private fun openExactAlarmSettings(): Boolean {
        val intents = mutableListOf<Intent>()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            intents.add(
                Intent(
                    Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM,
                    Uri.parse("package:$packageName")
                )
            )
        }
        intents.add(
            Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.parse("package:$packageName")
            )
        )
        for (intent in intents) {
            try {
                startActivity(intent)
                return true
            } catch (e: Exception) {
                // agli koshish
            }
        }
        return false
    }

    /// Backup ko asal file mein save karo (Android file picker,
    /// ACTION_CREATE_DOCUMENT): user jagah aur naam khud chunta hai,
    /// koi storage permission nahi chahiye. Result: "saved" /
    /// "cancelled" / "error".
    private fun saveBackupFile(
        text: String?,
        fileName: String?,
        result: MethodChannel.Result
    ) {
        if (text.isNullOrEmpty() || pendingFileResult != null) {
            result.success("error")
            return
        }
        pendingFileResult = result
        pendingSaveText = text
        try {
            val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                addCategory(Intent.CATEGORY_OPENABLE)
                type = "application/json"
                putExtra(
                    Intent.EXTRA_TITLE,
                    if (fileName.isNullOrEmpty()) "hilalwake-backup.json" else fileName
                )
            }
            @Suppress("DEPRECATION")
            startActivityForResult(intent, 4201)
        } catch (e: Exception) {
            completeFileResult("error")
        }
    }

    /// Backup file chun kar parho (ACTION_OPEN_DOCUMENT). Result map:
    /// {status: "ok"|"cancelled"|"error", text: String?}.
    private fun openBackupFile(result: MethodChannel.Result) {
        if (pendingFileResult != null) {
            result.success(mapOf("status" to "error", "text" to null))
            return
        }
        pendingFileResult = result
        try {
            val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                addCategory(Intent.CATEGORY_OPENABLE)
                type = "*/*"
                putExtra(
                    Intent.EXTRA_MIME_TYPES,
                    arrayOf("application/json", "text/plain")
                )
            }
            @Suppress("DEPRECATION")
            startActivityForResult(intent, 4202)
        } catch (e: Exception) {
            completeFileResult(mapOf("status" to "error", "text" to null))
        }
    }

    private fun completeFileResult(value: Any?) {
        val result = pendingFileResult
        pendingFileResult = null
        pendingSaveText = null
        result?.success(value)
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        val uri = data?.data
        when (requestCode) {
            4201 -> {
                if (resultCode != RESULT_OK || uri == null) {
                    completeFileResult("cancelled")
                    return
                }
                val text = pendingSaveText
                try {
                    contentResolver.openOutputStream(uri)?.use { out ->
                        out.write((text ?: "").toByteArray(Charsets.UTF_8))
                    } ?: throw IllegalStateException("no output stream")
                    completeFileResult("saved")
                } catch (e: Exception) {
                    completeFileResult("error")
                }
            }
            4202 -> {
                if (resultCode != RESULT_OK || uri == null) {
                    completeFileResult(mapOf("status" to "cancelled", "text" to null))
                    return
                }
                try {
                    val bytes = contentResolver.openInputStream(uri)?.use { input ->
                        // Backup chhota hota hai; 5 MB se bari file ghalat hai.
                        val buffer = ByteArray(5 * 1024 * 1024 + 1)
                        var total = 0
                        while (true) {
                            val read = input.read(buffer, total, buffer.size - total)
                            if (read < 0) break
                            total += read
                            if (total > 5 * 1024 * 1024) {
                                throw IllegalStateException("file too large")
                            }
                        }
                        buffer.copyOf(total)
                    } ?: throw IllegalStateException("no input stream")
                    completeFileResult(
                        mapOf(
                            "status" to "ok",
                            "text" to String(bytes, Charsets.UTF_8)
                        )
                    )
                } catch (e: Exception) {
                    completeFileResult(mapOf("status" to "error", "text" to null))
                }
            }
        }
    }

    /// Open the Android share sheet with plain text (backup export).
    private fun shareText(text: String?, subject: String?): Boolean {
        if (text.isNullOrEmpty()) return false
        return try {
            val intent = Intent(Intent.ACTION_SEND).apply {
                type = "text/plain"
                putExtra(Intent.EXTRA_TEXT, text)
                if (!subject.isNullOrEmpty()) putExtra(Intent.EXTRA_SUBJECT, subject)
            }
            startActivity(Intent.createChooser(intent, subject))
            true
        } catch (e: Exception) {
            false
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

    /// Full recorded azan playback inside the app (Settings test button).
    private fun playAzan(): Boolean {
        stopAzan()
        return try {
            val player = MediaPlayer.create(this, R.raw.azan) ?: return false
            player.setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ALARM)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build()
            )
            player.setOnCompletionListener { stopAzan() }
            azanPlayer = player
            player.start()
            true
        } catch (e: Exception) {
            false
        }
    }

    private fun stopAzan() {
        try {
            azanPlayer?.stop()
        } catch (e: Exception) {
            // ignore
        }
        azanPlayer?.release()
        azanPlayer = null
    }

    /// Android 12+ (API 31): ask the launcher to pin our widget.
    /// Returns false on older Android / unsupported launchers, where the
    /// app shows manual steps instead.
    private fun requestPinWidget(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return false
        return try {
            val manager = AppWidgetManager.getInstance(this)
            if (!manager.isRequestPinAppWidgetSupported) return false
            manager.requestPinAppWidget(
                ComponentName(this, HilalWakeWidgetProvider::class.java),
                null,
                null
            )
        } catch (e: Exception) {
            false
        }
    }

    override fun onDestroy() {
        stopAzan()
        // Never leave the Dart side hanging if the activity goes away.
        if (pendingResult != null) completePending(null)
        if (pendingFileResult != null) completeFileResult("cancelled")
        super.onDestroy()
    }
}

/// Compass heading for the Qibla page, streamed to Dart.
///
/// Prefers the rotation-vector sensor (fused, steadier); falls back
/// to accelerometer + magnetometer. Sends a map
/// {heading: degrees 0..360 from north, accuracy: SensorManager
/// status 0..3}, or null once when the phone has no compass sensor
/// at all, so the UI can show its static fallback. Listeners are
/// registered only while Dart is listening (Qibla page open).
private class CompassStreamHandler(private val context: Context) :
    EventChannel.StreamHandler, SensorEventListener {

    private var sink: EventChannel.EventSink? = null
    private var sensorManager: SensorManager? = null
    private var accuracy: Int = SensorManager.SENSOR_STATUS_ACCURACY_HIGH
    private var lastSentHeading: Double = Double.NaN
    private val gravity = FloatArray(3)
    private val geomagnetic = FloatArray(3)
    private var hasGravity = false
    private var hasGeomagnetic = false

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
        lastSentHeading = Double.NaN
        hasGravity = false
        hasGeomagnetic = false
        val manager =
            context.getSystemService(Context.SENSOR_SERVICE) as? SensorManager
        sensorManager = manager
        if (manager == null) {
            events?.success(null)
            return
        }
        val rotationVector = manager.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
        if (rotationVector != null) {
            manager.registerListener(this, rotationVector, SensorManager.SENSOR_DELAY_UI)
            return
        }
        val accelerometer = manager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
        val magnetometer = manager.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)
        if (accelerometer == null || magnetometer == null) {
            // No compass on this phone: tell Dart once, UI goes static.
            events?.success(null)
            return
        }
        manager.registerListener(this, accelerometer, SensorManager.SENSOR_DELAY_UI)
        manager.registerListener(this, magnetometer, SensorManager.SENSOR_DELAY_UI)
    }

    override fun onCancel(arguments: Any?) {
        sensorManager?.unregisterListener(this)
        sensorManager = null
        sink = null
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
        // Only the magnetic side matters for calibration warnings.
        if (sensor?.type == Sensor.TYPE_MAGNETIC_FIELD ||
            sensor?.type == Sensor.TYPE_ROTATION_VECTOR
        ) {
            this.accuracy = accuracy
        }
    }

    override fun onSensorChanged(event: SensorEvent?) {
        if (event == null || sink == null) return
        val rotation = FloatArray(9)
        val ok = when (event.sensor.type) {
            Sensor.TYPE_ROTATION_VECTOR -> {
                SensorManager.getRotationMatrixFromVector(rotation, event.values)
                true
            }
            Sensor.TYPE_ACCELEROMETER -> {
                System.arraycopy(event.values, 0, gravity, 0, 3)
                hasGravity = true
                hasGeomagnetic && SensorManager.getRotationMatrix(
                    rotation, null, gravity, geomagnetic
                )
            }
            Sensor.TYPE_MAGNETIC_FIELD -> {
                System.arraycopy(event.values, 0, geomagnetic, 0, 3)
                hasGeomagnetic = true
                hasGravity && SensorManager.getRotationMatrix(
                    rotation, null, gravity, geomagnetic
                )
            }
            else -> false
        }
        if (!ok) return
        val orientation = FloatArray(3)
        SensorManager.getOrientation(rotation, orientation)
        var heading = Math.toDegrees(orientation[0].toDouble())
        if (heading < 0) heading += 360.0
        // Throttle: only send when the needle would visibly move.
        if (!lastSentHeading.isNaN()) {
            var diff = Math.abs(heading - lastSentHeading)
            if (diff > 180.0) diff = 360.0 - diff
            if (diff < 0.5) return
        }
        lastSentHeading = heading
        sink?.success(mapOf("heading" to heading, "accuracy" to accuracy))
    }
}
