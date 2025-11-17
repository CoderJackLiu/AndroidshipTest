# 虚幻引擎 Android 项目

这是一个由虚幻引擎打包生成的 Android 应用项目。

## 项目结构

- `arm64/` - ARM64 架构的主要 Android 项目目录
  - `gradle/` - Gradle 构建配置和脚本
  - `src/` - Java 源代码
  - `jni/` - Native 库文件 (.so)
  - `res/` - Android 资源文件
  - `assets/` - 应用资源文件

## 构建说明

本项目使用 Gradle 构建系统。

### 构建 APK

在 `arm64/gradle/` 目录下运行：

```bash
gradlew assembleDebug    # 调试版本
gradlew assembleRelease  # 发布版本
```

或直接运行：
```bash
arm64/gradle/rungradle.bat
```

## 版本控制

本项目使用 Git 进行版本管理。已配置 `.gitignore` 排除构建产物和临时文件。

**重要说明**：由于 `.so` 库文件过大（libUnreal.so 约 250MB），已从版本控制中排除。首次构建前，请确保从虚幻引擎重新打包以生成这些文件。

## 打包为 AAR 库

如果需要将此项目打包为 AAR 库供其他项目使用：

### 方式 1：自动化脚本（推荐）

运行提供的 PowerShell 脚本：

```bash
powershell -ExecutionPolicy Bypass -File create_ue_aar.ps1
```

脚本会自动创建 `ue-library` 模块，然后：

```bash
cd arm64/gradle
gradlew :ue-library:assembleRelease
```

输出：`arm64/gradle/ue-library/build/outputs/aar/ue-library-release.aar`

### 方式 2：手动配置

详细步骤请参考 `create_aar_module.md` 文档。

**注意**：生成的 AAR 会包含大型 .so 文件，总大小约 250MB+

## 技术栈

- 虚幻引擎 (Unreal Engine)
- Android NDK
- Gradle 构建系统
- Java + JNI

