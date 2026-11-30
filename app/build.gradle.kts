import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

// versionCode must always increase: the pipeline passes the GitHub run number.
// Local builds fall back to 1.
val appVersionCode = (project.findProperty("versionCode") as String?)?.toInt() ?: 1

// Signing secrets come from environment variables injected by the pipeline.
// Nothing secret ever lives in this repository.
val keystorePath: String? = System.getenv("KEYSTORE_PATH")

android {
    namespace = "com.johnvega.therapylab"
    compileSdk = 36

    defaultConfig {
        applicationId = "com.johnvega.therapylab"
        minSdk = 26
        targetSdk = 36
        versionCode = appVersionCode
        versionName = "1.0.$appVersionCode"
    }

    signingConfigs {
        if (keystorePath != null) {
            create("release") {
                storeFile = file(keystorePath)
                storePassword = System.getenv("KEYSTORE_PASSWORD")
                keyAlias = System.getenv("KEY_ALIAS")
                keyPassword = System.getenv("KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        getByName("release") {
            // R8 shrinks and obfuscates release builds: the classic reason a
            // release build behaves differently from a debug build.
            isMinifyEnabled = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"))
            if (keystorePath != null) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }

    buildFeatures {
        buildConfig = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    lint {
        abortOnError = true
        // Lint findings are saved as evidence by the pipeline.
        xmlReport = true
        htmlReport = true
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(JvmTarget.JVM_17)
    }
}

dependencies {
    testImplementation("junit:junit:4.13.2")
}
