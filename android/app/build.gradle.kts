import java.security.KeyStore
import java.security.cert.X509Certificate
import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

dependencies {
  // Import the Firebase BoM
  implementation(platform("com.google.firebase:firebase-bom:34.18.0"))


  // TODO: Add the dependencies for Firebase products you want to use
  // When using the BoM, don't specify versions in Firebase dependencies
  implementation("com.google.firebase:firebase-analytics")
  
}

// Release (upload key) signing. Values come from android/key.properties, which is
// never committed; see android/key.properties.example. Debug builds do not need it.
val keyPropertiesFile = rootProject.file("key.properties")
val keyProperties = Properties().apply {
    if (keyPropertiesFile.isFile) {
        // Strip the BOM some Windows editors add; it would corrupt the first key.
        load(keyPropertiesFile.readText().removePrefix("\uFEFF").reader())
    }
}

fun keyProperty(name: String): String? =
    keyProperties.getProperty(name)?.takeIf { it.isNotBlank() }

// A relative storeFile is resolved against android/.
val releaseStoreFile = keyProperty("storeFile")?.let { rootProject.file(it.trim()) }
val releaseKeyAlias = keyProperty("keyAlias")?.trim()

android {
    namespace = "com.yakku.app"
    // Android 16 is API 36. Stay on 36, or higher if the Flutter SDK
    // already compiles against a newer platform.
    compileSdk = maxOf(flutter.compileSdkVersion, 36)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.yakku.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 33
        // Same floor as compileSdk: the app opts into Android 16 behavior
        // and still installs on newer releases.
        targetSdk = maxOf(flutter.targetSdkVersion, 36)
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "environment"

    productFlavors {
        create("dev") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "YAKKU Dev")
            manifestPlaceholders["appLinkHost"] = "heyyakku-web-git-develop-heyyakku33-9072.vercel.app"
        }

        create("staging") {
            dimension = "environment"
            applicationIdSuffix = ".staging"
            resValue("string", "app_name", "YAKKU Stage")
            manifestPlaceholders["appLinkHost"] = "heyyakku-web-git-staging-heyyakku33-9072.vercel.app"
        }

        create("production") {
            dimension = "environment"
            resValue("string", "app_name", "YAKKU")
            manifestPlaceholders["appLinkHost"] = "www.heyyakku.com"
        }
    }

    signingConfigs {
        create("release") {
            storeFile = releaseStoreFile
            storePassword = keyProperty("storePassword")
            keyAlias = releaseKeyAlias
            keyPassword = keyProperty("keyPassword")
        }
    }

    buildTypes {
        release {
            // Never the debug key. validate<Flavor>ReleaseConfig below stops the
            // build with a clear message if the upload key is not set up.
            signingConfig = signingConfigs.getByName("release")
            // Applied when minify/shrink is enabled; Razorpay keep rules in
            // proguard-rules.pro (https://pub.dev/packages/razorpay_flutter).
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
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

// Flutter hands --dart-define values to Gradle as comma-separated Base64.
val dartEnv: String? = (findProperty("dart-defines") as String?)
    .orEmpty()
    .split(",")
    .filter { it.isNotEmpty() }
    .map { String(Base64.getDecoder().decode(it)) }
    .lastOrNull { it.startsWith("ENV=") }
    ?.removePrefix("ENV=")

fun checkReleaseSigning() {
    fun fail(reason: String): Nothing = throw GradleException(
        "Release signing is not configured: $reason\n" +
            "Set up android/key.properties (see android/key.properties.example).",
    )

    if (!keyPropertiesFile.isFile) fail("${keyPropertiesFile.path} does not exist.")
    val missing = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
        .filter { keyProperty(it) == null }
    if (missing.isNotEmpty()) fail("key.properties is missing: ${missing.joinToString()}.")

    val store = releaseStoreFile!!
    val alias = releaseKeyAlias!!
    if (!store.isFile) fail("keystore not found at ${store.path}.")
    // The underlying exceptions are dropped on purpose: never echo credentials.
    val keyStore = try {
        KeyStore.getInstance(store, keyProperty("storePassword")!!.toCharArray())
    } catch (e: Exception) {
        fail("could not open the keystore. Check storePassword.")
    }
    if (!keyStore.isKeyEntry(alias)) fail("the keystore has no private key with alias '$alias'.")
    try {
        keyStore.getKey(alias, keyProperty("keyPassword")!!.toCharArray())
    } catch (e: Exception) {
        fail("could not unlock the key. Check keyPassword.")
    }
    val certificate = keyStore.getCertificate(alias) as X509Certificate
    if (certificate.subjectX500Principal.name.contains("CN=Android Debug")) {
        fail("'$alias' is an Android debug certificate.")
    }
}

// Runs before every release build (APK or AAB) of every flavor.
listOf("dev", "staging", "production").forEach { flavor ->
    val name = flavor.replaceFirstChar { it.uppercase() }
    val validate = tasks.register("validate${name}ReleaseConfig") {
        doLast {
            if (dartEnv != flavor) {
                throw GradleException(
                    "The $flavor flavor must be built with --dart-define=ENV=$flavor " +
                        "(got ${dartEnv?.let { "ENV=$it" } ?: "no ENV"}).",
                )
            }
            checkReleaseSigning()
        }
    }
    tasks.matching { it.name == "pre${name}ReleaseBuild" }.configureEach {
        dependsOn(validate)
    }
}

// Source of truth: ../../firebase/<flavor>/google-services.json
// Synced into android/app/src/<flavor>/ so the Google Services plugin can find them.
val firebaseRoot = rootProject.file("../firebase")
listOf("dev", "staging", "production").forEach { flavor ->
    val source = File(firebaseRoot, "$flavor/google-services.json")
    if (!source.exists()) {
        logger.warn("Missing Firebase Android config: ${source.path}")
        return@forEach
    }
    val destinationDir = file("src/$flavor")
    destinationDir.mkdirs()
    source.copyTo(File(destinationDir, "google-services.json"), overwrite = true)
}
