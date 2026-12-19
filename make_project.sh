#!/usr/bin/env bash
# يبني مجلدات مشروع أندرويد كاملة من الملفات المسطّحة في المستودع (لا حاجة لرفع أي مجلد)
set -euo pipefail
P=atlantes-app
rm -rf "$P"
mkdir -p "$P"
cat > "$P/settings.gradle.kts" <<'ATL_EOF_0'
pluginManagement { repositories { google(); mavenCentral(); gradlePluginPortal() } }
dependencyResolutionManagement { repositories { google(); mavenCentral() } }
rootProject.name = "AtlantesProgram"
include(":app")
ATL_EOF_0
mkdir -p "$P"
cat > "$P/build.gradle.kts" <<'ATL_EOF_1'
plugins {
    id("com.android.application") version "8.5.2" apply false
    id("org.jetbrains.kotlin.android") version "1.9.24" apply false
}
ATL_EOF_1
mkdir -p "$P"
cat > "$P/gradle.properties" <<'ATL_EOF_2'
org.gradle.jvmargs=-Xmx2g
android.useAndroidX=true
ATL_EOF_2
mkdir -p "$P/app"
cat > "$P/app/build.gradle.kts" <<'ATL_EOF_3'
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}
android {
    namespace = "com.atlantes.program"
    compileSdk = 34
    defaultConfig {
        applicationId = "com.atlantes.program"
        minSdk = 24
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"
    }
    signingConfigs {
        create("release") {
            storeFile = file("../atlantes.keystore")
            storePassword = "atlantes123"
            keyAlias = "atlantes"
            keyPassword = "atlantes123"
        }
    }
    buildTypes {
        release {
            isMinifyEnabled = false
            signingConfig = signingConfigs.getByName("release")
        }
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
    lint { abortOnError = false; checkReleaseBuilds = false }
}
dependencies {
    implementation("androidx.activity:activity-ktx:1.9.2")
}
ATL_EOF_3
mkdir -p "$P/app/src/main"
cat > "$P/app/src/main/AndroidManifest.xml" <<'ATL_EOF_4'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application
        android:allowBackup="true"
        android:icon="@drawable/ic_launcher"
        android:label="@string/app_name"
        android:supportsRtl="true"
        android:theme="@style/Theme.Atlantes">
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:configChanges="orientation|screenSize|keyboardHidden|uiMode|layoutDirection"
            android:windowSoftInputMode="adjustResize">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
ATL_EOF_4
mkdir -p "$P/app/src/main/java/com/atlantes/program"
cat > "$P/app/src/main/java/com/atlantes/program/MainActivity.kt" <<'ATL_EOF_5'
package com.atlantes.program

import android.annotation.SuppressLint
import android.os.Bundle
import android.webkit.JavascriptInterface
import android.webkit.WebChromeClient
import android.webkit.WebView
import android.webkit.WebViewClient
import androidx.activity.ComponentActivity
import androidx.activity.OnBackPressedCallback
import java.io.File

class MainActivity : ComponentActivity() {
    private lateinit var web: WebView
    private val saved get() = File(filesDir, "index.html")

    inner class Bridge {
        @JavascriptInterface
        fun save(html: String): Boolean = try {
            val tmp = File(filesDir, "index.html.tmp")
            tmp.writeText(html, Charsets.UTF_8)
            tmp.renameTo(saved)
        } catch (e: Exception) { false }
    }

    @SuppressLint("SetJavaScriptEnabled")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        web = WebView(this)
        setContentView(web)
        web.settings.javaScriptEnabled = true
        web.settings.domStorageEnabled = true
        web.settings.allowFileAccess = false
        web.webViewClient = WebViewClient()
        web.webChromeClient = WebChromeClient()
        web.addJavascriptInterface(Bridge(), "AndroidBridge")
        val html = if (saved.exists()) saved.readText(Charsets.UTF_8)
                   else assets.open("index.html").bufferedReader(Charsets.UTF_8).use { it.readText() }
        web.loadDataWithBaseURL("https://atlantes.local/", html, "text/html", "UTF-8", null)
        onBackPressedDispatcher.addCallback(this, object : OnBackPressedCallback(true) {
            override fun handleOnBackPressed() { finish() }
        })
    }
}
ATL_EOF_5
mkdir -p "$P/app/src/main/res/values"
cat > "$P/app/src/main/res/values/strings.xml" <<'ATL_EOF_6'
<resources><string name="app_name">برنامج الأطلنطس</string></resources>
ATL_EOF_6
mkdir -p "$P/app/src/main/res/values"
cat > "$P/app/src/main/res/values/themes.xml" <<'ATL_EOF_7'
<resources>
    <style name="Theme.Atlantes" parent="android:Theme.Material.Light.NoActionBar">
        <item name="android:statusBarColor">#F8F9FB</item>
        <item name="android:navigationBarColor">#F8F9FB</item>
        <item name="android:windowLightStatusBar">true</item>
    </style>
</resources>
ATL_EOF_7
mkdir -p "$P/app/src/main/res/drawable"
cat > "$P/app/src/main/res/drawable/ic_launcher.xml" <<'ATL_EOF_8'
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp" android:height="108dp" android:viewportWidth="108" android:viewportHeight="108">
    <path android:fillColor="#16171A" android:pathData="M0,0h108v108h-108z"/>
    <path android:fillColor="#CFE0FF" android:pathData="M54,22 L84,80 L24,80 Z"/>
    <path android:fillColor="#16171A" android:pathData="M54,42 L68,70 L40,70 Z"/>
</vector>
ATL_EOF_8
mkdir -p "$P/app/src/main/assets"
cp index.html "$P/app/src/main/assets/index.html"
cp atlantes.keystore "$P/atlantes.keystore"
echo "Android project generated:"
find "$P" -type f | sort
