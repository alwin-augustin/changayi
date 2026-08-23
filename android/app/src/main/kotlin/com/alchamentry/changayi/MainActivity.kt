package com.alchamentry.changayi

import android.graphics.Color
import android.os.Build
import android.os.Bundle
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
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
