param([string]$BuildType = "debug")
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$apkName = "app-$BuildType.apk"
Set-Location $scriptDir
Write-Host "=== Building APK ($BuildType) ===" -ForegroundColor Cyan
flutter build apk --$BuildType
if ($LASTEXITCODE -eq 0) {
    Copy-Item "build\app\outputs\flutter-apk\$apkName" $apkName -Force
    Write-Host "APK built: $scriptDir\$apkName" -ForegroundColor Green
} else {
    Write-Host "Build failed!" -ForegroundColor Red
}
