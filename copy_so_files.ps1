# PowerShell Script: Copy .so files to target project
# Purpose: Copy all .so files from Android project to AndroidshipTest project

$sourceRoot = "E:\AndroidAPP\AndroidShipping1\Android"
$targetRoot = "E:\AndroidAPP\AndroidShipping2\AndroidshipTest"

Write-Host "Starting to copy .so files..." -ForegroundColor Green
Write-Host "Source: $sourceRoot" -ForegroundColor Cyan
Write-Host "Target: $targetRoot" -ForegroundColor Cyan
Write-Host ""

# Find all .so files
$soFiles = Get-ChildItem -Path $sourceRoot -Filter "*.so" -Recurse -File

if ($soFiles.Count -eq 0) {
    Write-Host "No .so files found!" -ForegroundColor Red
    exit 1
}

Write-Host "Found $($soFiles.Count) .so files" -ForegroundColor Yellow
Write-Host ""

$copiedCount = 0
$skippedCount = 0

foreach ($file in $soFiles) {
    # Calculate relative path
    $relativePath = $file.FullName.Substring($sourceRoot.Length + 1)
    
    # Target file path
    $targetPath = Join-Path $targetRoot $relativePath
    $targetDir = Split-Path $targetPath -Parent
    
    # Skip build directory files (only copy source files)
    if ($relativePath -match "\\build\\") {
        Write-Host "[SKIP] $relativePath (build temporary file)" -ForegroundColor Gray
        $skippedCount++
        continue
    }
    
    # Create target directory
    if (-not (Test-Path $targetDir)) {
        New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
        Write-Host "[CREATE DIR] $targetDir" -ForegroundColor Blue
    }
    
    # Copy file
    try {
        Copy-Item -Path $file.FullName -Destination $targetPath -Force
        $fileSizeMB = [math]::Round($file.Length / 1MB, 2)
        Write-Host "[COPY] $relativePath ($fileSizeMB MB)" -ForegroundColor Green
        $copiedCount++
    }
    catch {
        Write-Host "[ERROR] Copy failed: $relativePath" -ForegroundColor Red
        Write-Host "Error message: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "===================== Copy Complete =====================" -ForegroundColor Green
Write-Host "Successfully copied: $copiedCount files" -ForegroundColor Green
Write-Host "Skipped files: $skippedCount files" -ForegroundColor Yellow
Write-Host "=========================================================" -ForegroundColor Green
Write-Host ""
Write-Host "Target directory: $targetRoot" -ForegroundColor Cyan
