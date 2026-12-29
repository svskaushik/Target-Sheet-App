import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing comes from the untracked android/key.properties: storeFile
// (relative to android/), storePassword, keyAlias and keyPassword.
val keyProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

android {
    namespace = "io.github.svskaushik.targetsheet"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "io.github.svskaushik.targetsheet"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            storeFile = keyProperties.getProperty("storeFile")?.let { rootProject.file(it) }
            storePassword = keyProperties.getProperty("storePassword")
            keyAlias = keyProperties.getProperty("keyAlias")
            keyPassword = keyProperties.getProperty("keyPassword")
        }
    }

    buildTypes {
        release {
            if (!keyProperties.isEmpty) signingConfig = signingConfigs.getByName("release")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

// Fails only when a release APK or bundle is being signed, never at configuration,
// so debug builds and manifest merging work without key.properties.
val checkReleaseSigning = tasks.register("checkReleaseSigning") {
    val missing = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
        .filter { keyProperties.getProperty(it).isNullOrBlank() }
    doLast {
        if (missing.isNotEmpty()) {
            throw GradleException(
                "Release signing is not set up: android/key.properties is absent or lacks " +
                    missing.joinToString() + ".",
            )
        }
    }
}
tasks.matching { it.name in setOf("validateSigningRelease", "packageRelease", "signReleaseBundle") }
    .configureEach { dependsOn(checkReleaseSigning) }

flutter {
    source = "../.."
}
