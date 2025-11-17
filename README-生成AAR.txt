========================================
   虚幻引擎 Android - 生成 AAR 说明
========================================

📦 最新生成的 AAR 信息
-----------------------
文件位置: arm64\gradle\app\build\outputs\aar\app-release.aar
文件大小: 93.03 MB (93,030,359 字节)
生成时间: 2025-11-17 13:54
支持架构: arm64-v8a only


🚀 快速生成 AAR (3 步)
-----------------------

步骤 1: 双击运行脚本
   build-aar.bat

步骤 2: 等待构建完成 (约 1-3 分钟)

步骤 3: 获取 AAR 文件
   位置: arm64\gradle\app\build\outputs\aar\app-release.aar


🔄 恢复为 APK 模式
-----------------------
如果需要继续构建 APK，运行:
   restore-apk-mode.bat


📋 手动操作步骤
-----------------------

1. 修改 build.gradle
   文件: arm64\gradle\app\build.gradle
   
   第 1 行改为:
   apply plugin: 'com.android.library'
   
   注释掉 applicationId (约第 10 行):
   // applicationId PACKAGE_NAME

2. 打开命令行，运行:
   cd /d E:\AndroidAPP\AndroidShipping1\Android\arm64\gradle
   gradlew :app:assembleRelease

3. AAR 文件位置:
   arm64\gradle\app\build\outputs\aar\app-release.aar


📚 详细文档
-----------------------
查看完整说明: 如何生成AAR.md


⚠️ 重要提示
-----------------------
1. 每次从 UE 重新打包后，需要重新生成 AAR
2. 生成 AAR 后记得恢复配置（如果还要构建 APK）
3. AAR 文件约 93 MB，需要足够的磁盘空间
4. 只支持 arm64-v8a 架构（不支持 32 位设备）


✅ 已创建的文件
-----------------------
build-aar.bat              # 自动生成 AAR 脚本
restore-apk-mode.bat       # 恢复 APK 模式脚本
如何生成AAR.md             # 详细操作指南
AAR_INTEGRATION_GUIDE.md   # 集成指南
INTEGRATION_CHECKLIST.md   # 集成检查清单


📞 常见问题
-----------------------
Q: 构建失败怎么办？
A: 运行 gradlew clean 清理后重试

Q: AAR 文件很小（几 KB）？
A: 构建失败了，查看错误日志

Q: 找不到 .so 文件？
A: 检查 arm64\gradle\app\src\main\jniLibs\ 目录

Q: 权限错误？
A: 以管理员身份运行脚本


========================================
生成时间: 约 1-3 分钟
最后更新: 2025-11-17
========================================

