#!/usr/bin/env pwsh
# MedTwin AI — Build Script
# Run this script after Flutter SDK is installed and in PATH

$FlutterPath = "$env:USERPROFILE\flutter\flutter\bin"
$env:PATH = "$FlutterPath;$env:PATH"

Write-Host "=== MedTwin AI Build Script ===" -ForegroundColor Cyan
Write-Host ""

# Check Flutter installation
Write-Host "1. Checking Flutter SDK..." -ForegroundColor Yellow
& flutter --version
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Flutter not found. Make sure Flutter SDK is extracted to $env:USERPROFILE\flutter\flutter" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "2. Getting dependencies..." -ForegroundColor Yellow
& flutter pub get
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: flutter pub get failed" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "3. Running analyzer..." -ForegroundColor Yellow
& flutter analyze
if ($LASTEXITCODE -ne 0) {
    Write-Host "WARNING: flutter analyze found issues (see above)" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "4. Running unit tests..." -ForegroundColor Yellow
& flutter test
if ($LASTEXITCODE -ne 0) {
    Write-Host "WARNING: Some tests failed (see above)" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "5. Building debug APK..." -ForegroundColor Yellow
& flutter build apk --debug
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: APK build failed (see above)" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "=== BUILD COMPLETE ===" -ForegroundColor Green
Write-Host "APK location: build\app\outputs\flutter-apk\app-debug.apk" -ForegroundColor Green
