import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The release key, from android/key.properties (git-ignored, see docs/android-release.md).
val keyProperties =
    Properties().apply {
        val file = rootProject.file("key.properties")
        if (file.exists()) file.inputStream().use { load(it) }
    }
// The settings of env/*.json, as Flutter hands them over.
val buildSettings =
    (project.findProperty("dart-defines") as String?).orEmpty().split(",").filter { it.isNotEmpty() }
        .map { String(Base64.getDecoder().decode(it)).split("=", limit = 2) }
        .associate { (name, value) -> name to value }

// What google-services.json would say. Android starts Firebase with it when a
// notification comes in while the game is closed.
val firebaseSettings =
    mapOf(
        "google_app_id" to "FIREBASE_ANDROID_APP_ID",
        "google_api_key" to "FIREBASE_API_KEY",
        "gcm_defaultSenderId" to "FIREBASE_SENDER_ID",
        "project_id" to "FIREBASE_PROJECT_ID",
    ).mapValues { (_, name) -> buildSettings[name].orEmpty() }
val hasFirebase = firebaseSettings.values.all { it.isNotEmpty() }
val hasReleaseKey = keyProperties.getProperty("storeFile") != null

// For an APK that people download by themselves. A store sends each phone only
// its own part, so its bundle stays as Android prefers it.
val isDirectDownload = providers.gradleProperty("directDownload").orNull == "true"

android {
    namespace = "dev.fawadiqbal.game_night"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures {
        resValues = true
    }

    defaultConfig {
        if (hasFirebase) firebaseSettings.forEach { (name, value) -> resValue("string", name, value) }
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "dev.fawadiqbal.game_night"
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
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                storeFile = rootProject.file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    if (isDirectDownload) {
        packaging {
            jniLibs {
                // Packed small: a third of the download, for some more room on the phone.
                useLegacyPackaging = true
                // Only emulators and a few laptops have such a processor.
                excludes += "lib/x86_64/**"
            }
        }
    }

    buildTypes {
        release {
            // Without the release key, sign with the debug key so `flutter run --release` works.
            signingConfig = signingConfigs.getByName(if (hasReleaseKey) "release" else "debug")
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

// The plugins' own, so that the app never has two.
val firebaseVersion = rootProject.project(":firebase_core").property("FirebaseSDKVersion")

dependencies {
    // Play nearby without any network, see NearbyRadio.kt.
    implementation("com.google.android.gms:play-services-nearby:19.3.0")
    // Reads QR codes, see CodeScanner.kt.
    implementation("com.google.android.gms:play-services-code-scanner:16.1.0")
    // Notifications, see Alerts.kt.
    implementation(platform("com.google.firebase:firebase-bom:$firebaseVersion"))
    implementation("com.google.firebase:firebase-messaging")
    implementation("com.google.firebase:firebase-installations")
}
