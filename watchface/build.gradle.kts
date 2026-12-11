plugins {
    id("com.android.application")
}

android {
    namespace = "com.shivendrasinghtanwar.decimaltime"
    compileSdk = 36

    defaultConfig {
        applicationId = "com.shivendrasinghtanwar.decimaltime"
        minSdk = 36
        targetSdk = 36
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}
