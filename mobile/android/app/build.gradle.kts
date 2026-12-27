plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "org.mediqore.mediqore"
    // The notification and permission packages need it (M5 FE-2). It does not
    // change which phones the app runs on (minSdk) or how it behaves (targetSdk).
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications needs it to schedule on older Android versions (M5 FE-5).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "org.mediqore.mediqore"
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

        // Plain HTTP is refused: the app talks to the server over HTTPS only
        // (M1 FE-2). Exceptions: debug builds (below) and the test APK built by
        // .github/workflows/apk.yml, which sets MEDIQORE_ALLOW_HTTP=true so
        // testers can use a server on a laptop on the same Wi-Fi.
        manifestPlaceholders["usesCleartextTraffic"] = (System.getenv("MEDIQORE_ALLOW_HTTP") == "true").toString()
    }

    // CI explicitly selects the retained key used by installed test APKs.
    System.getenv("MEDIQORE_TEST_KEYSTORE")?.let { testKeystore ->
        signingConfigs.getByName("debug") {
            storeFile = file(testKeystore)
            storePassword = "android"
            keyAlias = "androiddebugkey"
            keyPassword = "android"
        }
    }

    buildTypes {
        debug {
            // The API on the development machine, for example http://10.0.2.2:3000.
            manifestPlaceholders["usesCleartextTraffic"] = "true"
        }
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}
