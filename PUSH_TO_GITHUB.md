# Push to GitHub - Step-by-Step Guide

## For Your GitHub Account: Am4l-babu

---

## Prerequisites Check

First, make sure Git is installed:

```powershell
git --version
```

**If not installed:**
- Download: https://git-scm.com/download/win
- Install with default settings
- Restart terminal after installation

---

## Method 1: Automated Script (Easiest)

### Step 1: Create Repository on GitHub

1. Go to: https://github.com/Am4l-babu
2. Click **"New"** (green button) or go to: https://github.com/new
3. **Repository name**: `wled-distributed-control`
4. **Description**: "Flutter app for distributed WLED LED control"
5. **Visibility**: Choose Public or Private
6. **IMPORTANT**: ❌ Do NOT check "Add a README file"
7. Click **"Create repository"**

### Step 2: Run the Script

```powershell
cd c:\wled\wled_distributed_control
.\push_to_github.bat
```

The script will:
- ✅ Initialize Git
- ✅ Add all files
- ✅ Create initial commit
- ✅ Add your GitHub repo as remote
- ✅ Push to GitHub

**If prompted for credentials:**
- Username: `Am4l-babu`
- Password: Use a **Personal Access Token** (not your GitHub password)

---

## Method 2: Manual Commands

If you prefer to do it manually:

### Step 1: Create Repository on GitHub
(Same as above)

### Step 2: Run Commands

```powershell
# Navigate to project
cd c:\wled\wled_distributed_control

# Initialize Git
git init

# Add all files
git add .

# Create first commit
git commit -m "Initial commit: WLED Distributed Control Flutter App"

# Rename branch to main
git branch -M main

# Add your GitHub repo
git remote add origin https://github.com/Am4l-babu/wled-distributed-control.git

# Push to GitHub
git push -u origin main
```

---

## Authentication

### Option A: Use GitHub Desktop (Easiest)

1. Download: https://desktop.github.com
2. Install and sign in with your GitHub account
3. File → Add Local Repository
4. Choose: `c:\wled\wled_distributed_control`
5. Click "Publish repository"
6. Done!

### Option B: Personal Access Token

If command line asks for password:

1. **Go to**: https://github.com/settings/tokens
2. **Click**: "Generate new token" → "Generate new token (classic)"
3. **Note**: "WLED App"
4. **Expiration**: 90 days or No expiration
5. **Scopes**: Check ✅ `repo` (all sub-items)
6. **Click**: "Generate token"
7. **Copy** the token (it won't show again!)
8. **Use as password** when Git asks

### Option C: GitHub CLI

```powershell
# Install GitHub CLI
winget install GitHub.cli

# Authenticate
gh auth login

# Push
git push -u origin main
```

---

## Verify Upload

After pushing, verify:

1. Go to: https://github.com/Am4l-babu/wled-distributed-control
2. You should see all your files
3. Go to **"Actions"** tab
4. You should see "Build Android APK" workflow running
5. Wait 5-7 minutes for build to complete

---

## Download APK from GitHub

Once build completes:

1. Go to: https://github.com/Am4l-babu/wled-distributed-control/actions
2. Click on the latest **"Build Android APK"** run
3. Scroll down to **"Artifacts"** section
4. Click **"wled-control-app"** to download
5. Extract ZIP file
6. Get `app-release.apk`
7. Transfer to phone and install!

---

## Troubleshooting

### "Repository not found"
- **Cause**: Repository doesn't exist on GitHub yet
- **Fix**: Create repository first (Step 1)

### "Authentication failed"
- **Cause**: Wrong credentials
- **Fix**: Use Personal Access Token instead of password

### "Updates were rejected"
- **Cause**: Repository already has content
- **Fix**: Use `git push -f origin main` (WARNING: overwrites remote)

### "Git not recognized"
- **Cause**: Git not installed or not in PATH
- **Fix**: Install Git from https://git-scm.com

---

## Future Updates

When you make changes to the code:

```powershell
# Save your changes
git add .
git commit -m "Description of changes"
git push

# GitHub Actions will automatically build new APK!
```

---

## Your Repository URLs

- **Main**: https://github.com/Am4l-babu/wled-distributed-control
- **Actions**: https://github.com/Am4l-babu/wled-distributed-control/actions
- **Releases**: https://github.com/Am4l-babu/wled-distributed-control/releases

---

## Quick Command Reference

```powershell
# Check status
git status

# View commit history
git log --oneline

# See what changed
git diff

# Push changes
git add .
git commit -m "Your message"
git push

# Pull latest changes
git pull
```

---

## Next Steps

1. ✅ Create repository on GitHub
2. ✅ Run `push_to_github.bat` or manual commands
3. ✅ Wait for GitHub Actions to build APK (5-7 min)
4. ✅ Download APK from Actions tab
5. ✅ Install on your phone!

Good luck! 🚀
