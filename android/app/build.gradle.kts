plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.test_app"

    compileSdk = 36
    ndkVersion = "29.0.14206865"   // ← change if your installed version differs

  
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId = "com.example.test_app"
        minSdk = flutter.minSdkVersion
        targetSdk = 34
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        getByName("release") {
            // Use debug signing for now unless you have a release key configured
            signingConfig = signingConfigs.getByName("debug") 
            
            isMinifyEnabled = true
            isShrinkResources = false // Set to true only if you have many assets
            
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

flutter {
    source = "../.."
}


dependencies {
    // This bundles the face detection model inside your APK (~10MB larger)
    // but ensures it works immediately on every device without a download.
    implementation("com.google.mlkit:face-detection:16.1.7")
}