import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// App name under the icon and on the home-screen widget: read from
// lib/app_info.dart, so the name is changed in one place (see that file).
val appName: String = Regex("""appName\s*=\s*'([^']+)'""")
    .find(rootProject.file("../lib/app_info.dart").readText())
    ?.groupValues?.get(1) ?: "LagnaChat"

// Release signing (Play Store upload key). Passwords live in
// android/key.properties, which is gitignored and never committed:
//   storePassword=...
//   keyPassword=...
//   keyAlias=upload
//   storeFile=C:/Users/you/keys/lagnachat-upload.jks
// If the file is missing (e.g. a fresh clone), release builds fall back to
// the debug key so `flutter run --release` still works; such a build can NOT
// be uploaded to Play. Steps: hadahana-app/play-store/publish-checklist.md.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}
val hasUploadKey = keystorePropertiesFile.exists()

android {
    namespace = "lk.lagnachat.app"
    compileSdk = 37 // flutter_local_notifications needs 37 (targetSdk stays 36)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications needs Java 8+ APIs on old phones.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "lk.lagnachat.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = 36 // Play Store: Android 16 required from 2026-08-31
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // AdMob app id: Google's TEST id for debug/profile builds, so no real
        // ad is ever shown while developing. Release uses ours (below).
        manifestPlaceholders["admobAppId"] = "ca-app-pub-3940256099942544~3347511713"
        manifestPlaceholders["appName"] = appName
    }

    signingConfigs {
        if (hasUploadKey) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasUploadKey) {
                signingConfigs.getByName("release")
            } else {
                logger.warn("android/key.properties not found: release build is signed with the DEBUG key (not uploadable to Play).")
                signingConfigs.getByName("debug")
            }
            // Real AdMob app id (LagnaChat, lk.lagnachat.app).
            manifestPlaceholders["admobAppId"] = "ca-app-pub-6700526102533982~9156719456"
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
}
