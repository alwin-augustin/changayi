pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    // 9.3.2 is the first 9.3 patch whose bundled lint no longer crashes under
    // JDK 17 (lintVitalAnalyzeRelease called the JDK 21 API
    // List.removeLast(); issuetracker.google.com/issues/522845800).
    id("com.android.application") version "9.3.2" apply false
    id("com.google.gms.google-services") version "4.4.4" apply false
}

include(":app")
