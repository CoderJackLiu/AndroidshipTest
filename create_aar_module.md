# 虚幻引擎 Android 项目转 AAR 方案

## 方案：双模块结构（推荐）

### 项目结构
```
Android/
├── app/                    # 原有的应用模块（保留作为测试）
├── ue-library/            # 新建：UE 核心库模块（输出 AAR）
│   ├── build.gradle       # library 配置
│   ├── src/
│   │   └── main/
│   │       ├── java/      # UE Java 代码
│   │       ├── jniLibs/   # .so 文件
│   │       ├── res/       # 资源文件
│   │       └── AndroidManifest.xml
└── settings.gradle        # 包含两个模块
```

### 实施步骤

#### 步骤 1：创建 Library Module 目录结构
```bash
mkdir -p arm64/gradle/ue-library/src/main/java
mkdir -p arm64/gradle/ue-library/src/main/jniLibs/arm64-v8a
mkdir -p arm64/gradle/ue-library/src/main/res
mkdir -p arm64/gradle/ue-library/src/main/assets
```

#### 步骤 2：复制核心文件
- 复制 `src/main/java/com/epicgames/` 到 library
- 复制 `jniLibs/` 中的 .so 文件到 library
- 复制必要的资源文件到 library
- 创建精简的 AndroidManifest.xml

#### 步骤 3：配置 Library 的 build.gradle
```gradle
apply plugin: 'com.android.library'

android {
    namespace 'com.epicgames.unreal'
    compileSdk 33
    ndkVersion '25.1.8937393'
    
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 33
        
        ndk {
            abiFilters 'arm64-v8a'
        }
    }
    
    buildTypes {
        release {
            minifyEnabled false
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt')
        }
    }
    
    sourceSets {
        main {
            jni.srcDirs = []
            jniLibs.srcDirs = ['src/main/jniLibs']
        }
    }
}

dependencies {
    implementation 'androidx.appcompat:appcompat:1.6.1'
    implementation 'androidx.lifecycle:lifecycle-extensions:2.2.0'
}
```

#### 步骤 4：更新 settings.gradle
```gradle
include ':app'
include ':ue-library'
```

#### 步骤 5：生成 AAR
```bash
cd arm64/gradle
./gradlew :ue-library:assembleRelease
```

输出位置：`ue-library/build/outputs/aar/ue-library-release.aar`

---

## 关键考虑点

### 1. Activity 和 Application 处理
- **GameActivity** 和 **SplashActivity** 保留在 library 中
- 使用 library 的 app 需要在自己的 Manifest 中声明这些 Activity

### 2. 资源文件
- 图标、启动页等可以在集成时由宿主 APP 提供
- 布局文件保留在 library 中

### 3. Native 库
- 所有 .so 文件必须包含在 AAR 中
- 注意 ABI 过滤器配置

### 4. 依赖管理
- 尽量减少第三方依赖
- 使用 `api` 暴露必要的依赖给使用方
- 使用 `implementation` 隐藏内部依赖

### 5. 混淆配置
如果需要混淆，创建 `proguard-rules.pro`：
```proguard
# Keep UE classes
-keep class com.epicgames.** { *; }
-keep class com.YourCompany.** { *; }

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}
```

---

## AAR 使用方式

### 方式 1：本地引用
```gradle
dependencies {
    implementation files('libs/ue-library-release.aar')
}
```

### 方式 2：Maven 本地仓库
```gradle
repositories {
    maven { url 'file:///path/to/local/maven/repo' }
}

dependencies {
    implementation 'com.epicgames:ue-library:1.0.0'
}
```

### 方式 3：Maven 远程仓库（生产环境）
发布到私有 Maven 仓库或 JitPack

---

## 注意事项

1. **AAR 大小限制**：libUnreal.so 约 250MB，AAR 会很大
2. **分包方案**：考虑将 .so 文件单独发布，使用时动态下载
3. **版本管理**：建议对每个 UE 版本生成对应的 AAR 版本号
4. **权限声明**：确保 library 的 Manifest 声明了所需权限
5. **初始化**：提供清晰的初始化接口给集成方

---

## 替代方案：精简版 AAR

如果 AAR 太大，可以考虑：

### 方案 A：动态加载 .so
- AAR 中不包含 .so 文件
- 首次运行时从服务器下载 .so
- 解压到 `nativeLibraryDir`

### 方案 B：分 ABI 打包
- 分别打包 arm64-v8a、armeabi-v7a 等
- 根据设备架构选择对应的 AAR

### 方案 C：插件化方案
- 核心逻辑打成 AAR
- .so 文件作为插件包单独管理

