# GitHub Actions - Automated APK Building

## What is GitHub Actions?

GitHub Actions automatically builds your APK in the cloud **without installing Flutter on your PC**. Perfect if you:
- Don't want to install Flutter locally
- Want automatic builds on every code change
- Need to share APKs with others easily

---

## Setup Guide (5 Minutes)

### Step 1: Create GitHub Repository

1. **Go to GitHub**: https://github.com
2. **Sign in** (or create free account)
3. **Click "New Repository"**:
   - Name: `wled-distributed-control`
   - Privacy: Public or Private (your choice)
   - Click "Create repository"

---

### Step 2: Push Your Code to GitHub

**Option A: Using GitHub Desktop (Easiest)**

1. Download GitHub Desktop: https://desktop.github.com
2. Install and sign in
3. Click "Add" → "Add Existing Repository"
4. Choose: `c:\wled\wled_distributed_control`
5. Click "Publish repository"

**Option B: Using Command Line**

```powershell
cd c:\wled\wled_distributed_control

# Initialize git (if not already)
git init

# Add all files
git add .

# Commit
git commit -m "Initial commit - WLED Distributed Control app"

# Add remote (replace YOUR_USERNAME)
git remote add origin https://github.com/YOUR_USERNAME/wled-distributed-control.git

# Push
git branch -M main
git push -u origin main
```

---

### Step 3: Enable GitHub Actions

The workflow file is already created at `.github/workflows/build-apk.yml`

1. **Go to your repository** on GitHub
2. Click "Actions" tab
3. You should see "Build Android APK" workflow
4. **It runs automatically** on every push!

---

### Step 4: Download Built APK

After pushing code or manually triggering:

1. **Go to "Actions" tab** in your GitHub repository
2. Click on the latest **"Build Android APK"** workflow run
3. Scroll down to **"Artifacts"** section
4. Click **"wled-control-app"** to download
5. Extract ZIP and get `app-release.apk`
6. **Transfer to phone and install!**

---

## Manual Trigger Build

You can build anytime without pushing code:

1. Go to "Actions" tab
2. Select "Build Android APK" workflow
3. Click "Run workflow" button
4. Click green "Run workflow"
5. Wait 5-10 minutes
6. Download APK from artifacts

---

## Workflow Features

✅ **Automatic triggers:**
- Every push to `main` branch
- Every pull request
- Manual trigger via UI

✅ **What it does:**
- Sets up Flutter environment
- Gets all dependencies
- Runs tests
- Builds release APK
- Uploads APK as downloadable artifact

✅ **Retention:**
- APK artifacts kept for 30 days
- Automatic cleanup after expiry

---

## View Build Status

After pushing code, you'll see:
- ✓ Green checkmark = Build succeeded
- ✗ Red X = Build failed (check logs)
- 🟡 Yellow circle = Build in progress

---

## Create Releases (Optional)

For versioned releases:

1. **Tag your code:**
   ```powershell
   git tag v1.0.0
   git push origin v1.0.0
   ```

2. **GitHub Actions automatically:**
   - Builds APK
   - Creates GitHub Release
   - Attaches APK to release

3. **Users can download** from Releases page

---

## Cost

GitHub Actions is **FREE** for:
- Public repositories: Unlimited minutes
- Private repositories: 2,000 minutes/month

**Each build takes:** ~5-7 minutes

**You get:** ~285 free builds/month (private repos)

---

## File Structure

Your repository should look like:

```
wled_distributed_control/
├── .github/
│   └── workflows/
│       └── build-apk.yml    ✅ Created!
├── android/
├── lib/
├── pubspec.yaml
└── README.md
```

---

## Troubleshooting

### "No workflows found"
- **Solution**: Make sure `.github/workflows/build-apk.yml` exists
- Push it to GitHub: `git add .github && git commit -m "Add workflow" && git push`

### Build fails
- **Solution**: Click on failed run → View logs
- Common issues:
  - Dependency conflicts → Update `pubspec.yaml`
  - Test failures → Check test files

### Can't download artifact
- **Solution**: Artifacts only available for 30 days
- Re-run the workflow to rebuild

---

## Benefits vs Local Installation

| Feature | GitHub Actions | Local Flutter |
|---------|---------------|---------------|
| Setup time | 5 minutes | 15-25 minutes |
| Disk space used | 0 MB | 2-5 GB |
| Build speed | 5-7 minutes | 2-10 minutes |
| PC requirements | None | Windows 10+ |
| Internet needed | Yes (download APK) | Only first time |
| Share builds | Easy (GitHub link) | Manual |

---

## Next Steps

1. ✅ Code is on GitHub
2. ✅ Workflow is configured
3. ✅ Every push builds APK automatically
4. 📱 Download APK from Actions tab
5. 📲 Install on phone!

---

## Example: Quick Update Workflow

When you make changes:

```powershell
# Edit code
code lib/screens/home_screen.dart

# Save changes
git add .
git commit -m "Updated home screen"
git push

# Wait 5-7 minutes
# Go to GitHub Actions tab
# Download new APK
# Install on phone
```

That's it! No Flutter installation needed! 🎉
