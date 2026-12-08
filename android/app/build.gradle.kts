plugins {
    id("com.android.application")
    // El plugin de Flutter va después de los de Android y Kotlin.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.custronix.explorador_territorial"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Pendiente: definir un Application ID propio y único (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.custronix.explorador_territorial"
        // Más información: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Toma la versión de pubspec.yaml. Con APK divididos, Flutter suma 1000 * ABI_VERSION
        // (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions).
        // Para forzar versionCode, usa `-P force-version-code-ignoring-abi=true` al compilar.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Pendiente: agregar una firma propia para release.
            // Por ahora firma con las llaves de debug para que `flutter run --release` funcione.
            signingConfig = signingConfigs.getByName("debug")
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
