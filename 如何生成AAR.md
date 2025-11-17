# 虚幻引擎 Android 项目 - 生成 AAR 操作步骤

## 📋 方法一：自动脚本（推荐 ⭐）

### 步骤 1: 双击运行脚本
```
双击: build-aar.bat
```

### 步骤 2: 等待构建完成
脚本会自动：
1. ✅ 备份原始配置
2. ✅ 切换到 library 模式
3. ✅ 构建 AAR
4. ✅ 显示 AAR 文件位置

### 步骤 3: 获取 AAR 文件
AAR 文件位置：
```
arm64\gradle\app\build\outputs\aar\app-release.aar
```

### 步骤 4: 恢复原始模式（如果需要）
如果想继续构建 APK：
```
双击: restore-apk-mode.bat
```

---

## 📋 方法二：手动操作

### 步骤 1: 修改 build.gradle

打开文件：
```
arm64\gradle\app\build.gradle
```

修改第 1 行：
```gradle
# 修改前:
apply plugin: 'com.android.application'

# 修改后:
apply plugin: 'com.android.library'
```

注释掉 applicationId（约第 10 行）:
```gradle
# 修改前:
applicationId PACKAGE_NAME

# 修改后:
// applicationId PACKAGE_NAME
```

### 步骤 2: 打开命令行

按 `Win + R`，输入 `cmd`，回车

### 步骤 3: 切换目录

```bash
cd /d E:\AndroidAPP\AndroidShipping1\Android\arm64\gradle
```

### 步骤 4: 构建 AAR

```bash
gradlew :app:assembleRelease
```

等待构建完成（约 1-3 分钟）

### 步骤 5: 找到 AAR 文件

位置：
```
E:\AndroidAPP\AndroidShipping1\Android\arm64\gradle\app\build\outputs\aar\app-release.aar
```

大小：约 92-95 MB

### 步骤 6: 恢复配置（重要！）

如果还要构建 APK，记得恢复 `build.gradle`：
- 改回 `apply plugin: 'com.android.application'`
- 取消注释 `applicationId PACKAGE_NAME`

---

## 📦 AAR 文件信息

### 生成的文件
- **文件名**: `app-release.aar`
- **大小**: 约 92 MB
- **包含**:
  - ✅ Java/Kotlin 类
  - ✅ Native 库 (.so 文件)
  - ✅ Android 资源
  - ✅ AndroidManifest
  - ✅ ProGuard 规则

### 支持的架构
- ✅ arm64-v8a
- ❌ 不支持 32 位（armeabi-v7a）
- ❌ 不支持模拟器（x86）

### 系统要求
- **最低 Android 版本**: 5.0 (API 21)
- **推荐 Android 版本**: 13.0 (API 33+)

---

## ⚠️ 注意事项

### 1. 备份很重要
运行脚本前会自动备份，手动操作时请自己备份 `build.gradle`

### 2. 每次从 UE 打包后
如果重新从虚幻引擎打包了 Android 项目：
- 需要重新生成 AAR
- 原来的修改会被覆盖

### 3. 清理构建缓存
如果构建出错，先清理：
```bash
gradlew clean
```

### 4. 查看详细日志
如果构建失败，使用：
```bash
gradlew :app:assembleRelease --info
```

---

## 🚀 快速验证 AAR

### 检查 AAR 是否完整

1. **文件大小检查**
   - 应该是 90+ MB
   - 如果只有几 KB，说明构建失败

2. **内容检查**
   - 将 `.aar` 重命名为 `.zip`
   - 解压查看是否包含 `jni/arm64-v8a/libUnreal.so`

3. **快速测试**
   - 将 AAR 放到测试项目的 `libs/` 目录
   - 添加依赖并编译
   - 看是否能正常编译

---

## 📝 构建日志位置

如果构建失败，查看日志：
```
arm64\gradle\app\build\outputs\logs\
```

---

## 🔄 完整流程图

```
开始
  ↓
运行 build-aar.bat
  ↓
自动备份配置文件
  ↓
切换到 library 模式
  ↓
执行 Gradle 构建
  ↓
构建成功？
  ├─ 是 → 生成 app-release.aar → 完成 ✅
  └─ 否 → 查看错误日志 → 修复问题 → 重新构建
  ↓
(可选) 运行 restore-apk-mode.bat
  ↓
恢复为 APK 模式
```

---

## 💡 常见问题

### Q1: 构建时提示找不到 gradlew
**A**: 确保在 `arm64\gradle` 目录下运行命令

### Q2: 提示权限错误
**A**: 以管理员身份运行命令行或脚本

### Q3: 构建卡住不动
**A**: 
- 检查网络（Gradle 可能在下载依赖）
- 等待 3-5 分钟
- 按 `Ctrl+C` 取消后重试

### Q4: AAR 文件很小（只有几 KB）
**A**: 构建失败了，检查命令行的错误信息

### Q5: 找不到 .so 文件
**A**: 
- 确保 `arm64\gradle\app\src\main\jniLibs\` 目录存在
- 检查 `.so` 文件是否在 `.gitignore` 中被忽略了
- 重新从 UE 打包项目

---

## 📞 需要帮助？

如果遇到问题：
1. 查看构建日志
2. 检查 Gradle 版本
3. 确认 Android SDK 已正确安装
4. 查看 `build\outputs\logs\` 目录下的日志文件

---

## ✅ 完成清单

生成 AAR 后检查：
- [ ] AAR 文件存在
- [ ] 文件大小正常（90+ MB）
- [ ] 包含 .so 文件
- [ ] 可以在测试项目中使用
- [ ] (如需要) 已恢复 APK 模式

---

**生成时间**: 约 1-3 分钟（取决于电脑性能）  
**AAR 位置**: `arm64\gradle\app\build\outputs\aar\app-release.aar`  
**恢复脚本**: `restore-apk-mode.bat`

