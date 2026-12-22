import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing (CONTRIBUTING.md "Ký bản phát hành"): android/key.properties is
// gitignored. Without it, release builds fall back to the debug key — fine for
// `flutter run --release`, rejected by Play.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseKeystore = keystorePropertiesFile.exists()
if (hasReleaseKeystore) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "vn.phuongloan.bakery"
    // Plugins need SDK 36 / NDK >= 27 (flutter_secure_storage, printing…);
    // Flutter 3.32 defaults to 35 / 26. Both are backward compatible.
    compileSdk = 36
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // Permanent once published to Play — never change.
        applicationId = "vn.phuongloan.bakery"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // Play's automatic protection needs API 24+ (flutter_secure_storage 10
        // alone needs 23; Flutter 3.32 defaults to 21).
        minSdk = 24
        // Play requires API 36 (Flutter 3.32 defaults to 35). Android 16 enforces
        // edge-to-edge and predictive back — the app opts out of neither.
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Environments (CONTRIBUTING.md): pair each with its Dart config, e.g.
    //   fvm flutter run --flavor dev --dart-define-from-file=config/dev.json
    // dev installs side by side with prod (own id + label).
    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            resValue("string", "app_name", "Bakery Dev")
        }
        create("prod") {
            dimension = "env"
            resValue("string", "app_name", "Phương Loan Bakery")
        }
    }

    signingConfigs {
        if (hasReleaseKeystore) {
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
            signingConfig = signingConfigs.getByName(
                if (hasReleaseKeystore) "release" else "debug",
            )
        }
    }
}

flutter {
    source = "../.."
}

// Push notifications and crash reports need android/app/google-services.json
// from Firebase (docs/push-notifications.md). Without it the app still builds
// and runs, with both turned off.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
    apply(plugin = "com.google.firebase.crashlytics")
}
