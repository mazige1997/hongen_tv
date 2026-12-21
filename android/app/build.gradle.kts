@file:Suppress("DEPRECATION")

import java.io.File

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("org.jetbrains.kotlin.plugin.compose")
}

// ---------- 路径约定 ----------
// E:/hongen/hongen_tv/android/app -> E:/hongen/hongen_tv
val projectRoot = rootProject.projectDir.parentFile
val rustProjectDir = File(projectRoot, "rust")
val rustLibName = "libhongen_core.so"
val rustAbis = listOf("arm64-v8a", "armeabi-v7a")
val rustOutDir = File(rootProject.projectDir, "build/rust")
val rustTargetDir = File(rootProject.projectDir, "build/rust-target")

// ---------- Rust 协议核心交叉编译 ----------
// 复用新TV项目已验证的 cargo 直调方案(不依赖 cargo-ndk 插件)。
val buildRustCore by tasks.registering {
    group = "build"
    description = "cargo 交叉编译 hongen-core 到 jniLibs"
    outputs.dir(rustOutDir)
    inputs.dir(File(rustProjectDir, "core/src"))
    inputs.dir(File(rustProjectDir, "jni/src"))
    inputs.file(File(rustProjectDir, "Cargo.toml"))
    inputs.file(File(rustProjectDir, "Cargo.lock"))

    doLast {
        val isWindows = org.gradle.internal.os.OperatingSystem.current().isWindows
        val cargoHome = System.getenv("CARGO_HOME") ?: "${System.getProperty("user.home")}/.cargo"
        val cargo = File("$cargoHome/bin", if (isWindows) "cargo.exe" else "cargo")
        if (!cargo.isFile) throw GradleException("未找到 cargo,请先安装 Rust 工具链")

        val ndkDir = try {
            val d = android.ndkDirectory
            if (d.isDirectory) d else null
        } catch (t: Throwable) { null }
            ?: throw GradleException("未找到 Android NDK(需 25.2.9519653)")

        val ndkBin = ndkDir.resolve("toolchains/llvm/prebuilt")
            .listFiles()?.firstOrNull()?.resolve("bin")
            ?: throw GradleException("Android NDK 缺少 LLVM 工具链")

        rustAbis.forEach { abi ->
            val triple = when (abi) {
                "arm64-v8a" -> "aarch64-linux-android21"
                "armeabi-v7a" -> "armv7a-linux-androideabi21"
                else -> throw GradleException("不支持的 ABI: $abi")
            }
            val target = when (abi) {
                "arm64-v8a" -> "aarch64-linux-android"
                else -> "armv7-linux-androideabi"
            }
            val clang = ndkBin.resolve("$triple-clang${if (isWindows) ".cmd" else ""}")
            val pb = ProcessBuilder(
                listOf(
                    cargo.absolutePath, "build", "--release",
                    "--target", target,
                    "--manifest-path", File(rustProjectDir, "jni/Cargo.toml").absolutePath
                )
            )
            pb.environment()["CC"] = clang.absolutePath
            pb.environment()["AR"] = ndkBin.resolve("llvm-ar${if (isWindows) ".exe" else ""}").absolutePath
            pb.environment()["CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER"] = clang.absolutePath
            pb.environment()["CARGO_TARGET_ARMV7_LINUX_ANDROIDEABI_LINKER"] = clang.absolutePath
            pb.environment()["CARGO_TARGET_DIR"] = rustTargetDir.absolutePath
            val flagsKey = "CARGO_TARGET_${target.uppercase().replace('-', '_')}_RUSTFLAGS"
            pb.environment()[flagsKey] = listOfNotNull(
                pb.environment()[flagsKey]?.takeIf { it.isNotBlank() },
                "-C link-arg=-Wl,-z,max-page-size=16384"
            ).joinToString(" ")
            pb.directory(rustProjectDir)
            pb.inheritIO()
            if (pb.start().waitFor() != 0) throw GradleException("Rust 编译失败: $abi")

            val so = File(rustTargetDir, "$target/release/$rustLibName")
            if (!so.isFile) throw GradleException("Rust 未生成 $abi/$rustLibName")
            val dest = File(rustOutDir, abi).apply { mkdirs() }
            so.copyTo(File(dest, rustLibName), overwrite = true)

            val symbols = String(File(dest, rustLibName).readBytes(), Charsets.ISO_8859_1)
            listOf(
                "Java_com_hongen_tv_core_NativeCore_libVersion",
                "Java_com_hongen_tv_core_NativeCore_md5Hex",
                "Java_com_hongen_tv_core_NativeCore_signNormal",
                "Java_com_hongen_tv_core_NativeCore_callJson",
                "Java_com_hongen_tv_core_NativeCore_fetchGet",
            ).forEach { symbol ->
                if (!symbols.contains(symbol)) throw GradleException("$abi/$rustLibName 缺少 JNI 导出 $symbol")
            }
        }
    }
}

tasks.matching { it.name.contains("Release") || it.name.contains("Debug") }.configureEach {
    if (name.startsWith("merge") && name.endsWith("JniLibFolders")) dependsOn(buildRustCore)
}

android {
    namespace = "com.hongen.tv"
    compileSdk = 35

    defaultConfig {
        applicationId = "com.hongen.tv"
        minSdk = 24
        targetSdk = 35
        versionCode = 453
        versionName = "4.5.3-md3-rust"
        ndkVersion = "25.2.9519653"

        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
        vectorDrawables { useSupportLibrary = true }
    }

    buildTypes {
        debug { isMinifyEnabled = false }
        release {
            isMinifyEnabled = false
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }

    buildFeatures { compose = true }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    // 与 Flutter 版一致: 产出 v7a / arm64 / universal 三个 APK。
    splits {
        abi {
            isEnable = true
            reset()
            include("armeabi-v7a", "arm64-v8a")
            isUniversalApk = true
        }
    }

    sourceSets {
        getByName("main") {
            jniLibs.srcDir(rustOutDir)
        }
    }

    packaging {
        jniLibs { pickFirsts += listOf("lib/*/libc++_shared.so") }
    }

    lint {
        checkReleaseBuilds = false
        abortOnError = false
    }

    applicationVariants.configureEach {
        val variant = this
        outputs.configureEach {
            (this as? com.android.build.gradle.internal.api.BaseVariantOutputImpl)?.let { impl ->
                val abi = impl.getFilter("ABI")?.let { it as? com.android.build.gradle.internal.api.VariantOutputFilter }?.identifier
                impl.outputFileName = if (abi != null) {
                    "app-${abi}-release.apk"
                } else {
                    "app-release.apk"
                }
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
    }
}

dependencies {
    // 版本锚点: 官方 JetStreamCompose gradle/libs.versions.toml (BOM 2025.02.00 / tv-material 1.0.0)
    val composeBom = platform("androidx.compose:compose-bom:2025.02.00")
    implementation(composeBom)
    implementation("androidx.activity:activity-compose:1.10.1")
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.ui:ui-tooling-preview")
    implementation("androidx.compose.foundation:foundation")
    implementation("androidx.tv:tv-material:1.0.0")
    implementation("androidx.compose.material3:material3")
    implementation("androidx.compose.material:material-icons-extended")
    implementation("androidx.lifecycle:lifecycle-viewmodel-compose:2.8.7")
    implementation("androidx.lifecycle:lifecycle-runtime-compose:2.8.7")
    implementation("androidx.lifecycle:lifecycle-runtime-ktx:2.8.7")
    implementation("androidx.navigation:navigation-compose:2.8.8")
    implementation("androidx.core:core-ktx:1.15.0")
    implementation("androidx.core:core-splashscreen:1.0.1")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.10.2")
    implementation("io.coil-kt:coil-compose:2.7.0")
    // Media3 播放器 (官方 JetStream VideoPlayerScreen 用 media3-ui-compose 的 PlayerSurface)
    implementation("androidx.media3:media3-exoplayer:1.6.0-beta01")
    implementation("androidx.media3:media3-datasource:1.6.0-beta01")
    implementation("androidx.media3:media3-ui-compose:1.6.0-beta01")
    debugImplementation("androidx.compose.ui:ui-tooling")
}
