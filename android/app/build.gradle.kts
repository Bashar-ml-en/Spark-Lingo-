plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.sparklingo.spark_lingo"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.sparklingo.spark_lingo"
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

    // The owner's test key, set only by .github/workflows/trial-apk.yml. The
    // store's upload key is a different one and comes with M5.
    val trialKeystore: String? = System.getenv("TRIAL_KEYSTORE")
    if (trialKeystore != null) {
        signingConfigs.create("trial") {
            storeFile = file(trialKeystore)
            storeType = "PKCS12"
            storePassword = System.getenv("TRIAL_KEYSTORE_PASSWORD")
            keyAlias = "trial"
            keyPassword = System.getenv("TRIAL_KEYSTORE_PASSWORD")
        }
    }

    buildTypes {
        release {
            // Without the test key, the debug key, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName(if (trialKeystore != null) "trial" else "debug")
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
