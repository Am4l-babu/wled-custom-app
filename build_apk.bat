@echo off
echo ============================================
echo WLED Distributed Control - APK Builder
echo ============================================
echo.

echo Step 1: Installing dependencies...
call flutter pub get
if %ERRORLEVEL% NEQ 0 (
    echo Error: Failed to get dependencies
    pause
    exit /b 1
)

echo.
echo Step 2: Building release APK...
call flutter build apk --release
if %ERRORLEVEL% NEQ 0 (
    echo Error: Failed to build APK
    pause
    exit /b 1
)

echo.
echo ============================================
echo SUCCESS! APK built successfully
echo ============================================
echo.
echo Location: build\app\outputs\flutter-apk\app-release.apk
echo.
echo To install:
echo 1. Copy the APK to your phone
echo 2. Open it and tap "Install"
echo 3. You may need to enable "Install from Unknown Sources"
echo.
pause
