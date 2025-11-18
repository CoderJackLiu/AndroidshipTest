# 虚幻引擎 Android 项目

虚幻引擎 5.6.1 打包生成的 Android 项目，支持生成 APK 和 AAR 库文件。

## 项目信息

- **虚幻引擎版本**: 5.6.1
- **架构支持**: ARM64-v8a
- **最低 Android 版本**: Android 10 (API 29)
- **目标 Android 版本**: Android 13 (API 33)

## 项目结构

```
Android/
├── arm64/                          # ARM64 架构主目录
│   └── gradle/                     # Gradle 构建系统
│       ├── app/                    # 应用模块
│       │   ├── src/main/
│       │   │   ├── assets/         # UE 资源文件
│       │   │   ├── jniLibs/        # Native 库 (.so)
│       │   │   ├── java/           # Java 源代码
│       │   │   └── res/            # Android 资源
│       │   └── build.gradle        # 构建配置
│       └── gradlew.bat             # Gradle 包装脚本
├── build-aar.bat                   # AAR 构建脚本（推荐）
├── restore-apk-mode.bat            # 恢复 APK 模式脚本
└── README.md                       # 本文档
```

## 快速开始

### 构建 APK

```bash
cd arm64/gradle
gradlew assembleDebug       # 调试版本
gradlew assembleRelease     # 发布版本
```

输出位置：`arm64/gradle/app/build/outputs/apk/`

### 生成 AAR 库

#### 方法 1：自动脚本（推荐）

1. **双击运行**：`build-aar.bat`
2. **等待构建**：约 1-3 分钟
3. **获取文件**：`arm64\gradle\app\build\outputs\aar\app-release.aar`
4. **恢复模式**（可选）：双击 `restore-apk-mode.bat`

#### 方法 2：手动构建

**步骤 1**：修改 `arm64/gradle/app/build.gradle`

```gradle
// 改为 library 模式
apply plugin: 'com.android.library'

// 注释掉 applicationId
// applicationId PACKAGE_NAME
```

**步骤 2**：构建 AAR

```bash
cd arm64/gradle
gradlew :app:assembleRelease
```

**步骤 3**：恢复配置（如需继续构建 APK）

```gradle
// 改回 application 模式
apply plugin: 'com.android.application'

// 取消注释
applicationId PACKAGE_NAME
```

## AAR 文件信息

### 生成的 AAR

- **文件名**: `app-release.aar`
- **大小**: 约 250-300MB
- **包含内容**:
  - ✅ Java/Kotlin 类
  - ✅ Native 库 (libUnreal.so 等)
  - ✅ Android 资源和 Manifest
  - ✅ ProGuard 规则

### 使用 AAR

将生成的 AAR 集成到 Android 项目：

1. 复制 `app-release.aar` 到目标项目的 `app/libs/` 目录
2. 重命名为 `ue-library.aar`
3. 在 `build.gradle.kts` 中添加依赖：

```kotlin
dependencies {
    implementation(files("libs/ue-library.aar"))
    
    // 必需的依赖
    implementation("androidx.lifecycle:lifecycle-extensions:2.2.0")
    implementation("androidx.multidex:multidex:2.0.1")
    implementation("com.google.android.gms:play-services-base:18.5.0")
    implementation("com.google.android.gms:play-services-auth:21.2.0")
    implementation("com.google.android.gms:play-services-games-v2:20.1.2")
}
```

4. 配置 `AndroidManifest.xml` 权限和组件
5. 复制 `assets` 资源文件（UECommandLine.txt, main.obb.png）

详细集成步骤请参考示例项目：`E:\AndroidAPP\MainApp\MainApp3`

## 版本控制

本项目使用 Git 管理，已配置 `.gitignore` 排除：
- ✅ 构建产物（build/）
- ✅ IDE 文件（.idea/, *.iml）
- ✅ 临时文件（.gradle/, local.properties）
- ⚠️ **大型 .so 文件已排除**（约 250MB）

**重要**：首次克隆后需要从虚幻引擎重新打包以生成 `.so` 文件。

## 常见问题

### Q: 构建时提示找不到 gradlew？
A: 确保在 `arm64/gradle` 目录下运行命令。

### Q: AAR 文件很小（只有几 KB）？
A: 构建失败，查看控制台错误信息，通常是配置问题。

### Q: 找不到 .so 文件？
A: 检查 `arm64/gradle/app/src/main/jniLibs/arm64-v8a/` 目录，确保 libUnreal.so 等文件存在。

### Q: 构建时网络超时？
A: Gradle 在下载依赖，配置代理或等待完成。可使用镜像源加速。

### Q: 如何验证 AAR 是否完整？
A: 
1. 检查文件大小（应该 250MB+）
2. 将 `.aar` 改为 `.zip` 解压
3. 查看是否包含 `jni/arm64-v8a/libUnreal.so`

### Q: 每次从 UE 打包后需要做什么？
A: 重新生成 AAR，之前的手动修改会被覆盖。

## 脚本说明

### build-aar.bat

自动化 AAR 构建脚本，执行以下操作：
1. ✅ 自动备份 `build.gradle`
2. ✅ 切换到 library 模式
3. ✅ 执行 Gradle 构建
4. ✅ 显示 AAR 位置和大小

### restore-apk-mode.bat

恢复脚本，用于：
1. ✅ 从备份恢复 `build.gradle`
2. ✅ 切换回 APK 构建模式
3. ✅ 清理备份文件

## 技术栈

- **游戏引擎**: Unreal Engine 5.6.1
- **构建系统**: Gradle 8.x
- **NDK**: Android NDK r25+
- **语言**: Java + JNI (C++)
- **最低 SDK**: API 29 (Android 10)
- **目标 SDK**: API 33 (Android 13)

## 性能信息

- **APK 大小**: 约 300MB
- **AAR 大小**: 约 250MB
- **主要 .so 文件**: libUnreal.so (~220MB)
- **构建时间**: 1-3 分钟（取决于硬件）

## 注意事项

1. ⚠️ **仅支持 ARM64 设备**，不支持 32 位和模拟器
2. ⚠️ **大型文件**：Native 库文件体积较大，需确保足够的存储空间
3. ⚠️ **首次构建**：首次构建会下载依赖，可能需要较长时间
4. ⚠️ **设备要求**：需要支持 Vulkan 的设备以获得最佳性能
5. ⚠️ **重新打包**：每次从 UE 重新打包后，需要重新生成 AAR

## 集成示例

完整的集成示例项目：
- **路径**: `E:\AndroidAPP\MainApp\MainApp3`
- **特性**: 双进程架构，完美解决崩溃问题
- **文档**: 包含完整的集成指南和技术说明

---

**更新时间**: 2025-11-18  
**虚幻引擎**: UE 5.6.1  
**项目类型**: Android Library / Application
