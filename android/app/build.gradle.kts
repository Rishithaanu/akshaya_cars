// android/app/build.gradle.kts  (module-level)

plugins {
    id("com.android.application")
    id("kotlin-android")
    // Flutter plugin must be after Android/Kotlin
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services") // apply google services plugin for Firebase
}

android {
    namespace = "com.example.akshaya_cars"
    compileSdk = 36 // or use flutter.compileSdkVersion if defined in your project
    // ndkVersion not required here unless you set it

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.akshaya_cars"
        minSdk = flutter.minSdkVersion // set to your project's minSdk (or flutter.minSdkVersion)
        targetSdk = 36 // or flutter.targetSdkVersion
        versionCode = 1
        versionName = "1.0.0"
    }

    buildTypes {
        release {
            // keep debug signing or configure your signing here
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    // Use Firebase BoM - optional for Flutter plugins but safe to keep
    implementation(platform("com.google.firebase:firebase-bom:34.5.0"))

    // Optional native Firebase SDKs (analytics, auth, firestore)


    // Keep any other dependencies your project needs here
}

// Flutter-specific configuration
flutter {
    source = "../.."
}
