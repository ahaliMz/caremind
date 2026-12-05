package app.caremind.caremind

import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val lockScreenChannel = "app.caremind.caremind/lockscreen"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleIntentLockScreen(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleIntentLockScreen(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, lockScreenChannel)
            .setMethodCallHandler { call, result ->
                if (call.method == "setShowWhenLocked") {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    applyLockScreenFlags(enabled)
                    result.success(true)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun handleIntentLockScreen(intent: Intent?) {
        val payload = intent?.getStringExtra("payload") ?: ""
        val isEmergencyLaunch = payload.contains("EMERGENCY_SOS_ALARM")
        applyLockScreenFlags(isEmergencyLaunch)
    }

    @Suppress("DEPRECATION")
    private fun applyLockScreenFlags(enabled: Boolean) {
        runOnUiThread {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
                setShowWhenLocked(enabled)
                setTurnScreenOn(enabled)
            } else {
                if (enabled) {
                    window.addFlags(
                        WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                            WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
                    )
                } else {
                    window.clearFlags(
                        WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                            WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
                    )
                }
            }
        }
    }
}
