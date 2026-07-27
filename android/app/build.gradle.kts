plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.shahen"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true // Enable desugaring for Java 8+ features
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString() // Match Kotlin JVM target to Java 11
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID[](https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.shahen"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 23
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("com.google.firebase:firebase-auth:21.0.1")  // Firebase Authentication
    implementation("com.google.firebase:firebase-firestore:24.0.1")  // Firestore
    // Update desugaring library to meet the requirement
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // Add other Firebase dependencies if required
    // implementation("com.google.firebase:firebase-messaging:23.0.0")  // Firebase Messaging for push notifications
}

apply(plugin = "com.google.gms.google-services")