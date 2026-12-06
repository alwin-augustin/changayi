package com.alchamentry.changayi

import android.content.pm.PackageManager
import android.graphics.Color
import android.os.Build
import android.os.Bundle
import android.view.InputDevice
import android.view.MotionEvent
import android.view.ViewConfiguration
import androidx.core.view.ViewConfigurationCompat
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var deviceChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        deviceChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.alchamentry.changayi/device"
        ).also { channel ->
            channel.setMethodCallHandler { call, result ->
                if (call.method == "isWatch") {
                    result.success(
                        packageManager.hasSystemFeature(PackageManager.FEATURE_WATCH)
                    )
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    override fun dispatchGenericMotionEvent(ev: MotionEvent?): Boolean {
        if (ev != null &&
            ev.action == MotionEvent.ACTION_SCROLL &&
            ev.isFromSource(InputDevice.SOURCE_ROTARY_ENCODER) &&
            packageManager.hasSystemFeature(PackageManager.FEATURE_WATCH)
        ) {
            val scrollFactor = ViewConfigurationCompat.getScaledVerticalScrollFactor(
                ViewConfiguration.get(this),
                this,
            )
            // Negative axis value scrolls downward on Wear OS crowns/bezels.
            val delta = -ev.getAxisValue(MotionEvent.AXIS_SCROLL) * scrollFactor
            if (delta != 0f) {
                deviceChannel?.invokeMethod("rotaryScroll", delta.toDouble())
                return true
            }
        }
        return super.dispatchGenericMotionEvent(ev)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        // Edge-to-edge on every supported OS version. Android 15+ (targetSdk
        // 35+) enforces it regardless; opting in explicitly below keeps the
        // layout identical for older devices instead of diverging at 35.
        //
        // WindowCompat is used rather than androidx's enableEdgeToEdge()
        // because FlutterActivity extends android.app.Activity, not
        // ComponentActivity. Flutter's engine forwards the resulting window
        // insets to Dart as MediaQuery padding/viewInsets (SafeArea, the tab
        // bar, sheets and the keyboard all consume them).
        WindowCompat.setDecorFitsSystemWindows(window, false)
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.VANILLA_ICE_CREAM) {
            // Transparent system bars so paper shows through, matching what
            // Android 15+ does automatically. Deprecated setters, but they
            // remain the mechanism below API 35.
            @Suppress("DEPRECATION")
            window.statusBarColor = Color.TRANSPARENT
            @Suppress("DEPRECATION")
            window.navigationBarColor = Color.TRANSPARENT
        }
        super.onCreate(savedInstanceState)
    }
}
