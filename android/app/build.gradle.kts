import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // AGP 9 provides Kotlin compilation built in; do not apply kotlin-android.
    // The Flutter Gradle Plugin must be applied after the Android Gradle plugin.
    id("dev.flutter.flutter-gradle-plugin")
}

// Applied only once google-services.json exists (downloaded from the
// Firebase console), so builds keep working before the file is added.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}

val keystoreProperties = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) load(FileInputStream(f))
}

android {
    namespace = "com.alchamentry.changayi"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "com.alchamentry.changayi"
        // Firebase SDKs require 23+; plain floor otherwise stays at flutter.minSdkVersion.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "formFactor"

    productFlavors {
        create("mobile") {
            dimension = "formFactor"
            isDefault = true
            versionCode = flutter.versionCode
        }
        create("wear") {
            dimension = "formFactor"
            // Wear OS 3.0+ floor (API 30) and a non-overlapping versionCode
            // offset (+1,000,000) so phone/tablet and watch AABs share one Play
            // Console listing without versionCode collisions.
            minSdk = maxOf(flutter.minSdkVersion, 30)
            versionCode = 1_000_000 + flutter.versionCode
        }
    }

    signingConfigs {
        if (keystoreProperties.isNotEmpty()) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (keystoreProperties.isNotEmpty()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            // R8 full mode + resource shrinking: smaller APK, dead code and
            // unused resources stripped. Keep rules in proguard-rules.pro.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // WindowCompat for the explicit edge-to-edge opt-in in MainActivity.
    implementation("androidx.core:core-ktx:1.15.0")
}
