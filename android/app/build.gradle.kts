
import java.util.Properties
import org.gradle.api.GradleException

plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")

if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(keystorePropertiesFile.inputStream())
}

val releaseStoreFile = keystoreProperties.getProperty("storeFile").orEmpty()
val releaseStorePassword = keystoreProperties.getProperty("storePassword").orEmpty()
val releaseKeyAlias = keystoreProperties.getProperty("keyAlias").orEmpty()
val releaseKeyPassword = keystoreProperties.getProperty("keyPassword").orEmpty()

tasks.configureEach {
    if (name.contains("Release", ignoreCase = true)) {
        doFirst {
            if (!keystorePropertiesFile.exists()) {
                throw GradleException(
                    "Release signing failed: android/key.properties is missing."
                )
            }

            val missingProperties = listOf(
                "storeFile" to releaseStoreFile,
                "storePassword" to releaseStorePassword,
                "keyAlias" to releaseKeyAlias,
                "keyPassword" to releaseKeyPassword
            ).filter { it.second.isBlank() }.map { it.first }

            if (missingProperties.isNotEmpty()) {
                throw GradleException(
                    "Release signing failed. Missing properties: ${missingProperties.joinToString()}"
                )
            }

            if (!file(releaseStoreFile).exists()) {
                throw GradleException(
                    "Release signing failed: keystore file was not found."
                )
            }
        }
    }
}

android {
    namespace = "com.example.movixapp"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "com.example.movixapp"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
    }

    signingConfigs {
    create("release") {
        if (releaseStoreFile.isNotBlank()) {
            keyAlias = releaseKeyAlias
            keyPassword = releaseKeyPassword
            storeFile = file(releaseStoreFile)
            storePassword = releaseStorePassword
        }
    }
}

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
