import java.security.MessageDigest
import java.util.Properties
import groovy.json.JsonOutput

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// ── 正式 release 签名 ────────────────────────────────────────────────────────
// 密钥与口令存放在仓库外，android/key.properties 已被 .gitignore 忽略。
// 绝不再回退到 debug keystore：AGP 自动生成的 debug 密钥会随 ~/.android 漂移，
// 一旦漂移，新包就无法覆盖安装旧包（2026-12-20 事故，旧密钥已永久丢失）。
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}
val isReleaseBuild = gradle.startParameter.taskNames.any {
    it.contains("release", ignoreCase = true)
}
if (isReleaseBuild && !keystorePropertiesFile.exists()) {
    throw GradleException(
        "缺少 android/key.properties —— release 构建必须使用固定的正式签名密钥。" +
            "请复制 android/key.properties.example 并填入真实路径与口令。"
    )
}

// 每次 Android 构建自动记录实际源码输入指纹（包括未提交文件）。
// 热重载不会重建 native：诊断端明确标注该限制，不能拿它冒充热重载后源码版本。
val sourceRoot = projectDir.resolve("../..").canonicalFile
fun sha256(bytes: ByteArray) = MessageDigest.getInstance("SHA-256")
    .digest(bytes).joinToString("") { "%02x".format(it) }
fun readDiagnosticInputs() = fileTree(sourceRoot) {
    include("lib/**", "tool/*.dart", "assets/**", "shaders/**", "pubspec.yaml", "pubspec.lock")
    include("android/app/src/**", "android/**/*.gradle.kts", "android/gradle.properties")
}.files.filter { it.isFile }.sortedBy { it.relativeTo(sourceRoot).invariantSeparatorsPath }
    .associate { it.relativeTo(sourceRoot).invariantSeparatorsPath to sha256(it.readBytes()) }
val diagnosticInputs = readDiagnosticInputs()
val diagnosticTarget = project.findProperty("target")?.toString() ?: "lib/main.dart"
val diagnosticDefinesHash = sha256((project.findProperty("dart-defines")?.toString() ?: "").toByteArray())
val diagnosticBuildId = sha256((diagnosticInputs.entries.joinToString("\n") { "${it.key}:${it.value}" }
    + "\ntarget=$diagnosticTarget\ndefines=$diagnosticDefinesHash").toByteArray())
val diagnosticManifest = sourceRoot.resolve("build/diagnostics/$diagnosticBuildId.json")
diagnosticManifest.parentFile.mkdirs()
val diagnosticManifestData = mapOf(
    "buildId" to diagnosticBuildId, "target" to diagnosticTarget,
    "definesHash" to diagnosticDefinesHash, "files" to diagnosticInputs,
    "scope" to "android_source_snapshot_no_hot_reload",
    "sourceConsistency" to "not_checked"
)
diagnosticManifest.writeText(JsonOutput.toJson(diagnosticManifestData))
tasks.matching { it.name.startsWith("assemble") }.configureEach {
    doLast {
        val consistency = if (readDiagnosticInputs() == diagnosticInputs)
            "unchanged_through_build" else "changed_during_build"
        diagnosticManifest.writeText(JsonOutput.toJson(
            diagnosticManifestData + ("sourceConsistency" to consistency)))
    }
}

android {
    buildFeatures { buildConfig = true }
    namespace = "com.example.aicove_flutter"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.aicove_flutter"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        buildConfigField("String", "DIAGNOSTIC_BUILD_ID", "\"$diagnosticBuildId\"")
        // Ship 64-bit ARM only. Overrides the Flutter plugin's default ABI list, which would
        // otherwise also package plugin prebuilt libs for armeabi-v7a and x86_64.
        ndk { abiFilters.clear(); abiFilters += "arm64-v8a" }
    }

    // Compress native libs inside the APK (2026-10-12 decision). Releases are sideloaded from
    // GitHub, so download size beats the small install-time cost of extracting .so files.
    packaging { jniLibs { useLegacyPackaging = true } }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = keystoreProperties.getProperty("storeFile")?.let { file(it) }
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }

    buildTypes {
        release {
            // 固定使用正式签名密钥。缺失 key.properties 时上面的检查会直接让构建失败，
            // 不再静默回退到 debug keystore。
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}
