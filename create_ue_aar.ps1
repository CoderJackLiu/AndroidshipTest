# PowerShell Script: Create UE Library AAR Module
# Purpose: Convert Unreal Engine Android project to AAR library structure

param(
    [string]$projectRoot = "E:\AndroidAPP\AndroidShipping1\Android\arm64\gradle",
    [switch]$skipCopy = $false
)

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  UE Android to AAR Conversion Script  " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$libraryModuleName = "ue-library"
$libraryPath = Join-Path $projectRoot $libraryModuleName
$appPath = Join-Path $projectRoot "app"

# Step 1: Create library module structure
Write-Host "[Step 1] Creating library module structure..." -ForegroundColor Green

$directories = @(
    "src/main/java",
    "src/main/jniLibs/arm64-v8a",
    "src/main/res/values",
    "src/main/res/drawable",
    "src/main/res/layout",
    "src/main/assets"
)

foreach ($dir in $directories) {
    $fullPath = Join-Path $libraryPath $dir
    if (-not (Test-Path $fullPath)) {
        New-Item -ItemType Directory -Path $fullPath -Force | Out-Null
        Write-Host "  Created: $dir" -ForegroundColor Gray
    }
}

# Step 2: Copy Java source files
if (-not $skipCopy) {
    Write-Host ""
    Write-Host "[Step 2] Copying Java source files..." -ForegroundColor Green
    
    $javaSourcePath = Join-Path $appPath "src/main/java"
    $libraryJavaPath = Join-Path $libraryPath "src/main/java"
    
    if (Test-Path $javaSourcePath) {
        Copy-Item -Path "$javaSourcePath\*" -Destination $libraryJavaPath -Recurse -Force
        Write-Host "  Copied Java sources" -ForegroundColor Gray
    }
    
    # Step 3: Copy native libraries (.so files)
    Write-Host ""
    Write-Host "[Step 3] Copying native libraries..." -ForegroundColor Green
    
    $jniLibsSource = Join-Path $appPath "src/main/jniLibs"
    $jniLibsTarget = Join-Path $libraryPath "src/main/jniLibs"
    
    if (Test-Path $jniLibsSource) {
        Copy-Item -Path "$jniLibsSource\*" -Destination $jniLibsTarget -Recurse -Force
        $soFiles = Get-ChildItem -Path $jniLibsTarget -Filter "*.so" -Recurse
        Write-Host "  Copied $($soFiles.Count) .so files" -ForegroundColor Gray
    }
    
    # Step 4: Copy essential resources
    Write-Host ""
    Write-Host "[Step 4] Copying essential resources..." -ForegroundColor Green
    
    $resSource = Join-Path $appPath "src/main/res"
    $resTarget = Join-Path $libraryPath "src/main/res"
    
    # Copy layouts
    $layoutSource = Join-Path $resSource "layout"
    if (Test-Path $layoutSource) {
        Copy-Item -Path $layoutSource -Destination $resTarget -Recurse -Force
        Write-Host "  Copied layout resources" -ForegroundColor Gray
    }
    
    # Copy values (excluding app-specific strings if needed)
    $valuesSource = Join-Path $resSource "values"
    if (Test-Path $valuesSource) {
        Copy-Item -Path $valuesSource -Destination $resTarget -Recurse -Force
        Write-Host "  Copied values resources" -ForegroundColor Gray
    }
}

# Step 5: Create AndroidManifest.xml for library
Write-Host ""
Write-Host "[Step 5] Creating library AndroidManifest.xml..." -ForegroundColor Green

$manifestContent = @'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <!-- Permissions -->
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
    <uses-permission android:name="android.permission.VIBRATE" />
    <uses-permission android:name="android.permission.WAKE_LOCK" />

    <application>
        <!-- UE Game Activity -->
        <activity
            android:name="com.epicgames.unreal.GameActivity"
            android:exported="true"
            android:theme="@style/UETheme"
            android:screenOrientation="landscape"
            android:configChanges="orientation|keyboardHidden|screenSize">
        </activity>

        <!-- UE Splash Activity -->
        <activity
            android:name="com.epicgames.unreal.SplashActivity"
            android:exported="true"
            android:theme="@style/UESplashTheme"
            android:screenOrientation="landscape">
        </activity>
    </application>

</manifest>
'@

$manifestPath = Join-Path $libraryPath "src/main/AndroidManifest.xml"
Set-Content -Path $manifestPath -Value $manifestContent -Encoding UTF8
Write-Host "  Created AndroidManifest.xml" -ForegroundColor Gray

# Step 6: Create build.gradle for library
Write-Host ""
Write-Host "[Step 6] Creating library build.gradle..." -ForegroundColor Green

$buildGradleContent = @'
apply plugin: 'com.android.library'

android {
    namespace 'com.epicgames.unreal'
    compileSdk 33
    
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 33
        
        ndk {
            abiFilters 'arm64-v8a'
        }
        
        consumerProguardFiles 'consumer-rules.pro'
    }
    
    buildTypes {
        release {
            minifyEnabled false
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
    }
    
    buildFeatures {
        aidl true
        buildConfig true
    }
    
    compileOptions {
        sourceCompatibility JavaVersion.VERSION_1_8
        targetCompatibility JavaVersion.VERSION_1_8
    }
    
    sourceSets {
        main {
            jni.srcDirs = []
            jniLibs.srcDirs = ['src/main/jniLibs']
            aidl.srcDirs = java.srcDirs
        }
    }
    
    lintOptions {
        checkReleaseBuilds false
        abortOnError false
    }
}

dependencies {
    api 'androidx.appcompat:appcompat:1.6.1'
    api 'androidx.lifecycle:lifecycle-extensions:2.2.0'
    annotationProcessor 'androidx.lifecycle:lifecycle-compiler:2.6.1'
    
    constraints {
        implementation("org.jetbrains.kotlin:kotlin-stdlib-jdk7:[1.8.0,)")
        implementation("org.jetbrains.kotlin:kotlin-stdlib-jdk8:[1.8.0,)")
    }
}
'@

$buildGradlePath = Join-Path $libraryPath "build.gradle"
Set-Content -Path $buildGradlePath -Value $buildGradleContent -Encoding UTF8
Write-Host "  Created build.gradle" -ForegroundColor Gray

# Step 7: Create proguard-rules.pro
Write-Host ""
Write-Host "[Step 7] Creating ProGuard rules..." -ForegroundColor Green

$proguardContent = @'
# Keep Unreal Engine classes
-keep class com.epicgames.** { *; }
-keep class com.YourCompany.** { *; }

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep AIDL interfaces
-keep class * implements android.os.IInterface { *; }

# Keep custom views
-keep public class * extends android.view.View {
    public <init>(android.content.Context);
    public <init>(android.content.Context, android.util.AttributeSet);
    public <init>(android.content.Context, android.util.AttributeSet, int);
}
'@

$proguardPath = Join-Path $libraryPath "proguard-rules.pro"
Set-Content -Path $proguardPath -Value $proguardContent -Encoding UTF8
Write-Host "  Created proguard-rules.pro" -ForegroundColor Gray

# Step 8: Update settings.gradle
Write-Host ""
Write-Host "[Step 8] Updating settings.gradle..." -ForegroundColor Green

$settingsGradlePath = Join-Path $projectRoot "settings.gradle"
$settingsContent = Get-Content $settingsGradlePath -Raw -ErrorAction SilentlyContinue

if ($settingsContent -notmatch "include.*:$libraryModuleName") {
    Add-Content -Path $settingsGradlePath -Value "`ninclude ':$libraryModuleName'"
    Write-Host "  Added library module to settings.gradle" -ForegroundColor Gray
} else {
    Write-Host "  Library module already in settings.gradle" -ForegroundColor Gray
}

# Step 9: Create README for the library
Write-Host ""
Write-Host "[Step 9] Creating library README..." -ForegroundColor Green

$readmeContent = @'
# UE Library Module

This is the Unreal Engine library module that can be packaged as AAR.

## Build AAR

```bash
# Release version
gradlew :ue-library:assembleRelease

# Debug version
gradlew :ue-library:assembleDebug
```

## Output Location

- Release: `ue-library/build/outputs/aar/ue-library-release.aar`
- Debug: `ue-library/build/outputs/aar/ue-library-debug.aar`

## Integration

### Method 1: Local AAR
```gradle
dependencies {
    implementation files('libs/ue-library-release.aar')
}
```

### Method 2: Module dependency
```gradle
dependencies {
    implementation project(':ue-library')
}
```

## Important Notes

1. The AAR includes large .so files (~250MB for libUnreal.so)
2. Make sure your app's minSdkVersion >= 21
3. Add necessary permissions in your app's AndroidManifest.xml
4. Initialize UE properly in your Application class

## Usage Example

```java
// In your Activity
import com.epicgames.unreal.GameActivity;

public class MainActivity extends GameActivity {
    // Your implementation
}
```
'@

$readmePath = Join-Path $libraryPath "README.md"
Set-Content -Path $readmePath -Value $readmeContent -Encoding UTF8
Write-Host "  Created README.md" -ForegroundColor Gray

# Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Library Module Created Successfully!  " -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Yellow
Write-Host "1. Review the generated files in: $libraryPath" -ForegroundColor White
Write-Host "2. Sync Gradle project in Android Studio" -ForegroundColor White
Write-Host "3. Build AAR with: gradlew :ue-library:assembleRelease" -ForegroundColor White
Write-Host "4. Find AAR at: ue-library/build/outputs/aar/" -ForegroundColor White
Write-Host ""
Write-Host "Library path: $libraryPath" -ForegroundColor Cyan

