import java.util.Properties
import org.gradle.api.GradleException

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val releaseKeyProperties = Properties()
val releaseKeyPropertiesFile = rootProject.file("key.properties")
if (releaseKeyPropertiesFile.exists()) {
    releaseKeyPropertiesFile.inputStream().use { releaseKeyProperties.load(it) }
}

fun readSigningValue(propKey: String, envKey: String): String? {
    val fromProp = releaseKeyProperties.getProperty(propKey)?.trim()
    if (!fromProp.isNullOrEmpty()) return fromProp
    val fromEnv = System.getenv(envKey)?.trim()
    if (!fromEnv.isNullOrEmpty()) return fromEnv
    return null
}

val keystorePathValue = readSigningValue("storeFile", "ANDROID_KEYSTORE_PATH")
val keystorePasswordValue = readSigningValue("storePassword", "ANDROID_KEYSTORE_PASSWORD")
val keyAliasValue = readSigningValue("keyAlias", "ANDROID_KEY_ALIAS")
val keyPasswordValue = readSigningValue("keyPassword", "ANDROID_KEY_PASSWORD")
val resolvedKeystoreFile = keystorePathValue?.let { rootProject.file(it) }

val hasCompleteReleaseSigning =
    resolvedKeystoreFile != null &&
        resolvedKeystoreFile.exists() &&
        !keystorePasswordValue.isNullOrEmpty() &&
        !keyAliasValue.isNullOrEmpty() &&
        !keyPasswordValue.isNullOrEmpty()

android {
    namespace = "com.example.uno_x"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.example.uno_x"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasCompleteReleaseSigning) {
            create("release") {
                storeFile = resolvedKeystoreFile
                storePassword = keystorePasswordValue
                keyAlias = keyAliasValue
                keyPassword = keyPasswordValue
            }
        }
    }

    buildTypes {
        release {
            // Fail-closed release signing: NEVER fall back to debug keys.
            if (hasCompleteReleaseSigning) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }
}

gradle.taskGraph.whenReady {
    val runningReleaseTask = allTasks.any { task ->
        val name = task.name.lowercase()
        (name.contains("release") && (name.contains("assemble") || name.contains("bundle") || name.contains("package")))
    }
    if (runningReleaseTask && !hasCompleteReleaseSigning) {
        throw GradleException(
            "UNO X release signing is not configured. Create untracked 'android/key.properties' " +
                "(see 'android/key.properties.example') or set ANDROID_KEYSTORE_PATH, " +
                "ANDROID_KEYSTORE_PASSWORD, ANDROID_KEY_ALIAS, and ANDROID_KEY_PASSWORD.",
        )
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
