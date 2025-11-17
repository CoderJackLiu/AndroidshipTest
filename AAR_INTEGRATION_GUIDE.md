# 虚幻引擎 Android AAR 集成指南

## 📦 AAR 文件信息

**文件路径**: `E:\AndroidAPP\AndroidShipping1\Android\arm64\gradle\app\build\outputs\aar\app-release.aar`  
**文件大小**: 92.77 MB  
**包含内容**:
- ✅ Java/Kotlin 类文件 (classes.jar)
- ✅ Native 库 (.so 文件): libUnreal.so (249MB), libpsoservice.so, libswappy.so
- ✅ Android 资源 (res/)
- ✅ Assets 资源
- ✅ AndroidManifest.xml
- ✅ ProGuard 规则

---

## 🚀 集成步骤

### 1. 将 AAR 文件添加到项目

#### 方式 A: 本地 AAR 文件

1. 在你的 Android 项目中创建 `libs` 目录（如果不存在）
2. 复制 `app-release.aar` 到 `app/libs/` 目录
3. 在 `app/build.gradle` 中添加依赖：

```gradle
android {
    // ... 其他配置
}

dependencies {
    // 引入 UE AAR
    implementation files('libs/app-release.aar')
    
    // UE AAR 需要的依赖
    implementation 'androidx.appcompat:appcompat:1.6.1'
    implementation 'androidx.lifecycle:lifecycle-extensions:2.2.0'
    annotationProcessor 'androidx.lifecycle:lifecycle-compiler:2.6.1'
    
    // 如果使用 Google Play Services 功能（可选）
    implementation 'com.google.android.gms:play-services-auth:20.7.0'
    implementation 'com.google.android.gms:play-services-games:23.1.0'
}
```

#### 方式 B: Maven 本地仓库（推荐）

1. 创建发布脚本 `publish-aar-local.gradle`:

```gradle
apply plugin: 'maven-publish'

publishing {
    publications {
        release(MavenPublication) {
            groupId = 'com.epicgames.unreal'
            artifactId = 'ue-library'
            version = '1.0.0'
            
            artifact("$buildDir/outputs/aar/app-release.aar")
        }
    }
    repositories {
        maven {
            url = uri("$rootDir/../local-maven-repo")
        }
    }
}
```

2. 发布到本地仓库：
```bash
gradlew publishReleasePublicationToMavenLocal
```

3. 在其他项目中引用：
```gradle
repositories {
    maven { url 'path/to/local-maven-repo' }
}

dependencies {
    implementation 'com.epicgames.unreal:ue-library:1.0.0'
}
```

---

## ⚙️ 配置要求

### 1. 修改项目的 build.gradle

```gradle
android {
    compileSdk 34  // 最低 33
    
    defaultConfig {
        minSdkVersion 21  // 必须 >= 21
        targetSdkVersion 34
        
        ndk {
            abiFilters 'arm64-v8a'  // AAR 只包含 arm64-v8a
        }
    }
    
    compileOptions {
        sourceCompatibility JavaVersion.VERSION_1_8
        targetCompatibility JavaVersion.VERSION_1_8
    }
    
    packagingOptions {
        // 避免重复的 .so 文件冲突
        pickFirst 'lib/arm64-v8a/libUnreal.so'
        pickFirst 'lib/arm64-v8a/libpsoservice.so'
        pickFirst 'lib/arm64-v8a/libswappy.so'
    }
}
```

### 2. AndroidManifest.xml 配置

在你的 `AndroidManifest.xml` 中添加必要的权限和 Activity 声明：

```xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <!-- 必需的权限 -->
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" 
        android:maxSdkVersion="28" />
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"
        android:maxSdkVersion="32" />
    <uses-permission android:name="android.permission.VIBRATE" />
    <uses-permission android:name="android.permission.WAKE_LOCK" />

    <!-- 可选权限（根据需要） -->
    <uses-permission android:name="android.permission.ACCESS_WIFI_STATE" />
    <uses-permission android:name="android.permission.BLUETOOTH" 
        android:maxSdkVersion="30" />
    <uses-permission android:name="android.permission.BLUETOOTH_CONNECT" />

    <application
        android:name=".YourApplication"
        android:allowBackup="true"
        android:icon="@mipmap/ic_launcher"
        android:label="@string/app_name"
        android:theme="@style/Theme.YourApp">

        <!-- 主 Activity 继承自 UE GameActivity -->
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:theme="@style/UETheme"
            android:screenOrientation="landscape"
            android:configChanges="orientation|keyboardHidden|screenSize">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>

    </application>

</manifest>
```

---

## 💻 代码集成

### 1. 创建 MainActivity

```java
package com.yourcompany.yourapp;

import com.epicgames.unreal.GameActivity;

public class MainActivity extends GameActivity {
    
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        
        // UE 引擎会自动初始化
        // 你可以在这里添加自定义逻辑
    }
    
    @Override
    protected void onDestroy() {
        super.onDestroy();
        // 清理资源
    }
}
```

### 2. 创建 Application 类（可选但推荐）

```java
package com.yourcompany.yourapp;

import com.epicgames.unreal.GameApplication;

public class YourApplication extends GameApplication {
    
    @Override
    public void onCreate() {
        super.onCreate();
        
        // 全局初始化
    }
}
```

---

## 📋 完整依赖清单

在 `app/build.gradle` 中确保包含所有必需的依赖：

```gradle
dependencies {
    // UE AAR
    implementation files('libs/app-release.aar')
    
    // AndroidX 核心库（必需）
    implementation 'androidx.appcompat:appcompat:1.6.1'
    implementation 'androidx.core:core:1.12.0'
    implementation 'androidx.lifecycle:lifecycle-extensions:2.2.0'
    annotationProcessor 'androidx.lifecycle:lifecycle-compiler:2.6.1'
    
    // Google Play Services（如果 UE 项目使用了这些功能）
    implementation 'com.google.android.gms:play-services-auth:20.7.0'
    implementation 'com.google.android.gms:play-services-games:23.1.0'
    
    // Kotlin 标准库（如果项目使用 Kotlin）
    implementation 'org.jetbrains.kotlin:kotlin-stdlib:1.8.0'
}
```

---

## ⚠️ 常见问题和解决方案

### 1. 找不到 .so 文件

**错误**: `java.lang.UnsatisfiedLinkError: couldn't find libUnreal.so`

**解决方案**:
```gradle
android {
    defaultConfig {
        ndk {
            abiFilters 'arm64-v8a'  // 只支持 arm64-v8a
        }
    }
    
    splits {
        abi {
            enable false  // 禁用 ABI 分割
        }
    }
}
```

### 2. 资源冲突

**错误**: `Duplicate resources` 或 `Resource already defined`

**解决方案**:
```gradle
android {
    packagingOptions {
        exclude 'META-INF/NOTICE'
        exclude 'META-INF/LICENSE'
        pickFirst 'lib/*/libUnreal.so'
    }
}
```

### 3. 内存不足

**错误**: `OutOfMemoryError` 或 APK 构建失败

**解决方案**: 在 `gradle.properties` 中增加内存：
```properties
org.gradle.jvmargs=-Xmx4096m -XX:MaxPermSize=1024m
android.enableR8.fullMode=false
```

### 4. MultiDex 支持

如果方法数超过 64K，启用 MultiDex：

```gradle
android {
    defaultConfig {
        multiDexEnabled true
    }
}

dependencies {
    implementation 'androidx.multidex:multidex:2.0.1'
}
```

在 Application 类中：
```java
public class YourApplication extends GameApplication {
    @Override
    protected void attachBaseContext(Context base) {
        super.attachBaseContext(base);
        MultiDex.install(this);
    }
}
```

### 5. ProGuard / R8 混淆

如果启用了代码混淆，添加 ProGuard 规则（`proguard-rules.pro`）：

```proguard
# Keep Unreal Engine classes
-keep class com.epicgames.** { *; }
-keep class com.YourCompany.** { *; }

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep AIDL
-keep class * implements android.os.IInterface { *; }

# Keep GameActivity
-keep public class * extends com.epicgames.unreal.GameActivity {
    public <init>(...);
}
```

---

## 🎯 测试清单

集成完成后，请测试以下功能：

- [ ] 应用能正常启动
- [ ] UE 引擎能正常初始化并显示
- [ ] 触摸/输入响应正常
- [ ] 屏幕旋转处理正常
- [ ] 应用退出和后台切换正常
- [ ] 权限申请正常工作
- [ ] Native 库正确加载

---

## 📱 APK 大小优化建议

AAR 包含 250MB 的 libUnreal.so，会导致 APK 很大。优化方案：

### 1. 使用 Android App Bundle (AAB)
```gradle
android {
    bundle {
        language {
            enableSplit = true
        }
        density {
            enableSplit = true
        }
        abi {
            enableSplit = true
        }
    }
}
```

### 2. 分包策略
```gradle
android {
    splits {
        abi {
            enable true
            reset()
            include 'arm64-v8a'
            universalApk false
        }
    }
}
```

### 3. 动态加载方案（高级）

将 .so 文件从 AAR 中移出，首次运行时从服务器下载：
- 上传 libUnreal.so 到 CDN
- 应用首次启动时下载并验证
- 加载到 native library 目录

---

## 📦 分发 AAR

### 方式 1: 直接分发文件
直接分享 `app-release.aar` 文件给其他开发者

### 方式 2: Maven 私有仓库
使用 Nexus、Artifactory 或 GitLab Package Registry

### 方式 3: JitPack
1. 将项目推送到 GitHub
2. 在 JitPack.io 构建
3. 其他项目通过 JitPack 引用

---

## 🔧 需要的额外资源

### 当前 AAR 已包含：
- ✅ 所有 Java/Kotlin 类
- ✅ Native 库文件
- ✅ 基本资源和 Assets
- ✅ AndroidManifest 配置

### 可能需要额外提供（视具体项目而定）：

1. **游戏内容文件**
   - `.pak` 文件（游戏资源包）
   - `.obb` 文件（扩展文件）
   - 配置文件

2. **文档**
   - API 文档
   - 集成示例项目
   - 常见问题解答

3. **签名配置**（如果使用 Google Play Services）
   - SHA-1 证书指纹
   - google-services.json

4. **NDK 版本要求**
   - 建议 NDK r25 或更高

---

## 📞 技术支持

如遇到集成问题，请提供以下信息：
- Android Studio 版本
- Gradle 版本
- 目标设备信息
- 完整错误日志

---

## 版本历史

**v1.0.0** (2025-11-17)
- 初始版本
- 支持 arm64-v8a 架构
- Android API Level 21+

