import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing: android/key.properties (git-ignored, never committed).
val keystoreProperties = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) FileInputStream(f).use { load(it) }
}

// Android 6.0 APK: `flutter build apk -P yv.a6=true` (scripts/build/build_android6.ps1).
// Uses the API-23 compatible Flutter embedding, the patched libflutter.so and
// tor-android / wireguard AARs from android/a6 (same as YomiHub's android6 APK).
val a6 = (project.findProperty("yv.a6") as String?) == "true"

android {
    namespace = "com.yomihub.vpn"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    lint {
        checkReleaseBuilds = false
        abortOnError = false
    }

    defaultConfig {
        applicationId = "com.yomihub.vpn"
        minSdk = if (a6) 23 else 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // ART on Android 6 miscompiles the big R8-merged method-call handlers
        // (SIGSEGV at start) – interpret-only there, like YomiHub's android6 APK.
        manifestPlaceholders["vmSafeMode"] = if (a6) "true" else "false"
    }

    sourceSets {
        getByName("main") {
            java.srcDirs("src/main/kotlin")
            if (a6) {
                java.srcDirs("../a6/kotlin-src")
                jniLibs.srcDirs("../a6/jniLibs")
            }
        }
    }

    packaging {
        jniLibs {
            // xray / lyrebird run as their own processes from nativeLibraryDir
            useLegacyPackaging = true
            if (a6) {
                pickFirsts += listOf("**/libflutter.so", "**/libtor.so", "**/libyhcompat.so")
                keepDebugSymbols += listOf("**/libflutter.so", "**/libtor.so", "**/libyhcompat.so")
            }
        }
    }

    signingConfigs {
        create("release") {
            if (keystoreProperties.getProperty("storeFile") != null) {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (keystoreProperties.getProperty("storeFile") != null)
                signingConfigs.getByName("release") else signingConfigs.getByName("debug")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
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

if (a6) {
    configurations.all {
        exclude(group = "io.flutter", module = "flutter_embedding_release")
    }
}

dependencies {
    // Tor daemon + controller, WireGuard (Cloudflare WARP)
    if (a6) {
        implementation(files("../a6/libs/tor-android-0.4.9.13-yh23.aar"))
        implementation(files("../a6/libs/tunnel-1.0.20260102-yh23.aar"))
        implementation(files("../a6/libs/flutter_embedding_release-yh23.jar"))
        // transitive dependencies of the original flutter_embedding_release POM
        implementation("androidx.lifecycle:lifecycle-common:2.7.0")
        implementation("androidx.lifecycle:lifecycle-common-java8:2.7.0")
        implementation("androidx.lifecycle:lifecycle-process:2.7.0")
        implementation("androidx.lifecycle:lifecycle-runtime:2.7.0")
        implementation("androidx.fragment:fragment:1.7.1")
        implementation("androidx.annotation:annotation:1.8.1")
        implementation("androidx.tracing:tracing:1.2.0")
        implementation("androidx.core:core:1.13.1")
        implementation("androidx.window:window-java:1.2.0")
        implementation("com.getkeepsafe.relinker:relinker:1.4.5")
        implementation("androidx.exifinterface:exifinterface:1.4.1")
    } else {
        implementation("info.guardianproject:tor-android:0.4.9.13")
        implementation("com.wireguard.android:tunnel:1.0.20260102")
    }
    implementation("info.guardianproject:jtorctl:0.4.5.7")
    implementation("androidx.localbroadcastmanager:localbroadcastmanager:1.1.0")
    // OpenVPN engine (ics-openvpn) for OpenVPN profiles and SoftEther / VPN Gate
    implementation(files("libs/openvpn_library.aar"))
    implementation("androidx.appcompat:appcompat:1.7.0")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
