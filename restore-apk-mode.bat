@echo off
REM ===================================
REM 恢复为 APK 构建模式
REM ===================================

echo.
echo ========================================
echo  恢复 APK 构建模式
echo ========================================
echo.

cd /d "%~dp0arm64\gradle\app"

if exist build.gradle.backup (
    echo [恢复] 从备份恢复 build.gradle...
    copy /Y build.gradle.backup build.gradle >nul
    echo   已恢复为 application 模式
    echo.
    echo ========================================
    echo  恢复完成！现在可以构建 APK 了
    echo ========================================
) else (
    echo [错误] 找不到备份文件 build.gradle.backup
    echo   请手动恢复或重新从 UE 打包
)

echo.
pause

