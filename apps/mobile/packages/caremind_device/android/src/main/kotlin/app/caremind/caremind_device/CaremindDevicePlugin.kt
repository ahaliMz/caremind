package app.caremind.caremind_device

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.VibrationAttributes
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Reads the ring mode and runs the SOS alarm vibration.
 *
 * Registered as a plugin so it also works in the headless engine that firebase_messaging
 * starts for background messages (a channel set up in MainActivity would not exist there).
 */
class CaremindDevicePlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "app.caremind/device")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getRingerMode" -> {
                val audio = context.getSystemService(Context.AUDIO_SERVICE) as? AudioManager
                result.success(audio?.ringerMode ?: -1)
            }
            "startAlarmVibration" -> {
                val pattern = (call.argument<List<Int>>("pattern") ?: listOf(0, 800, 400, 800))
                    .map { it.toLong() }.toLongArray()
                val timeoutMs = (call.argument<Int>("timeoutMs") ?: 300_000).toLong()
                AlarmVibration.start(context, pattern, timeoutMs)
                result.success(null)
            }
            "stopAlarmVibration" -> {
                AlarmVibration.stop(context)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }
}

/** Process-wide so the background isolate can start it and the app UI can stop it. */
private object AlarmVibration {
    private val handler = Handler(Looper.getMainLooper())
    private val timeoutStop = Runnable { cancel(appContext) }
    private var appContext: Context? = null

    fun start(context: Context, pattern: LongArray, timeoutMs: Long) {
        appContext = context.applicationContext
        val vibrator = vibrator(context) ?: return
        vibrator.cancel()
        // Repeat from index 0 until stopped. Alarm usage keeps it vibrating in silent mode,
        // just like an alarm clock does.
        val effect = VibrationEffect.createWaveform(pattern, 0)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            vibrator.vibrate(effect, VibrationAttributes.createForUsage(VibrationAttributes.USAGE_ALARM))
        } else {
            @Suppress("DEPRECATION")
            vibrator.vibrate(
                effect,
                AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).build()
            )
        }
        handler.removeCallbacks(timeoutStop)
        handler.postDelayed(timeoutStop, timeoutMs)
    }

    fun stop(context: Context) {
        handler.removeCallbacks(timeoutStop)
        cancel(context)
    }

    private fun cancel(context: Context?) {
        context?.let { vibrator(it)?.cancel() }
    }

    private fun vibrator(context: Context): Vibrator? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            (context.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager)?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            context.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }
}
