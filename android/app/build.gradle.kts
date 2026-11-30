import java.io.FileInputStream
import java.util.Base64
import java.util.Properties

// Release signing key, kept out of git (android/key.properties and the
// keystore are ignored). Without it, release builds fall back to the debug
// key so `flutter build apk` keeps working while testing.
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties().apply {
    if (keystorePropertiesFile.exists()) {
        FileInputStream(keystorePropertiesFile).use { load(it) }
    }
}

// Values passed with --dart-define (Flutter hands them to Gradle encoded).
// Used for the Google Maps key, so it never has to be written in the code:
//   flutter build apk --dart-define=GOOGLE_MAPS_API_KEY=...
val dartDefines: Map<String, String> = run {
    val raw = project.findProperty("dart-defines") as String? ?: ""
    val result = mutableMapOf<String, String>()
    for (encoded in raw.split(",")) {
        if (encoded.isBlank()) continue
        val decoded = try {
            String(Base64.getDecoder().decode(encoded))
        } catch (e: IllegalArgumentException) {
            continue
        }
        val parts = decoded.split("=", limit = 2)
        if (parts.size == 2) result[parts[0]] = parts[1]
    }
    result
}

plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.flutter_application_1"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.flutter_application_1"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // Google Maps key for the shop maps (empty: the app uses its free
        // OpenStreetMap map instead).
        manifestPlaceholders["googleMapsApiKey"] =
            dartDefines["GOOGLE_MAPS_API_KEY"] ?: ""
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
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
            // Your own key when android/key.properties exists, so nobody else
            // can publish an "update" of the app; the debug key otherwise.
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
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
