@echo off
echo ============================================
echo Push WLED App to GitHub
echo ============================================
echo.

echo Step 1: Initializing Git repository...
git init
if %ERRORLEVEL% NEQ 0 (
    echo Error: Git not installed. Please install from https://git-scm.com
    pause
    exit /b 1
)

echo.
echo Step 2: Adding all files...
git add .

echo.
echo Step 3: Creating initial commit...
git commit -m "Initial commit: WLED Distributed Control Flutter App"

echo.
echo Step 4: Renaming branch to main...
git branch -M main

echo.
echo Step 5: Adding remote repository...
git remote add origin https://github.com/Am4l-babu/wled-custom-app.git

echo.
echo Step 6: Pushing to GitHub...
echo You may be prompted to sign in to GitHub...
git push -u origin main

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo ============================================
    echo Push failed! This might be because:
    echo 1. Repository doesn't exist yet on GitHub
    echo 2. Authentication failed
    echo 3. Repository already has content
    echo ============================================
    echo.
    echo Please:
    echo 1. Go to https://github.com/Am4l-babu
    echo 2. Create a new repository named: wled-custom-app
    echo 3. Make it PUBLIC or PRIVATE (your choice)
    echo 4. DO NOT initialize with README
    echo 5. Run this script again
    echo.
    pause
    exit /b 1
)

echo.
echo ============================================
echo SUCCESS! Code pushed to GitHub
echo ============================================
echo.
echo Repository URL: https://github.com/Am4l-babu/wled-custom-app
echo.
echo Next steps:
echo 1. Go to https://github.com/Am4l-babu/wled-custom-app
echo 2. Click "Actions" tab
echo 3. Wait 5-7 minutes for APK to build
echo 4. Download APK from artifacts
echo.
pause
