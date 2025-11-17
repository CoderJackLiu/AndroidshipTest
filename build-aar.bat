@echo off
REM ===================================
REM 虚幻引擎 Android 项目 - 生成 AAR
REM ===================================

echo.
echo ========================================
echo  虚幻引擎 Android AAR 构建脚本
echo ========================================
echo.

cd /d "%~dp0arm64\gradle\app"

echo [步骤 1/4] 备份原始 build.gradle...
if not exist build.gradle.backup (
    copy build.gradle build.gradle.backup >nul
    echo   已备份 build.gradle
) else (
    echo   备份文件已存在，跳过
)

echo.
echo [步骤 2/4] 修改为 library 模式...
powershell -Command "(Get-Content build.gradle) -replace \"apply plugin: 'com.android.application'\", \"apply plugin: 'com.android.library'\" | Set-Content build.gradle"
powershell -Command "(Get-Content build.gradle) -replace \"applicationId PACKAGE_NAME\", \"// applicationId PACKAGE_NAME\" | Set-Content build.gradle"
echo   已切换到 library 模式

echo.
echo [步骤 3/4] 构建 AAR (这可能需要几分钟)...
cd /d "%~dp0arm64\gradle"
call gradlew :app:assembleRelease

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo  构建成功！
    echo ========================================
    echo.
    echo [步骤 4/4] AAR 文件位置:
    echo   %~dp0arm64\gradle\app\build\outputs\aar\app-release.aar
    echo.
    
    REM 显示文件大小
    for %%F in ("%~dp0arm64\gradle\app\build\outputs\aar\app-release.aar") do (
        set size=%%~zF
        set /a sizeMB=!size!/1048576
    )
    echo   文件大小: 约 %sizeMB% MB
    echo.
    
    echo [可选] 恢复为 APK 模式:
    echo   运行: restore-apk-mode.bat
    echo.
    echo ========================================
) else (
    echo.
    echo ========================================
    echo  构建失败！
    echo ========================================
    echo.
    echo 请检查错误信息
)

pause

