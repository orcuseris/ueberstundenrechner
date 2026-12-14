# Überstundenrechner – combined editable Android project

This folder combines the two original, untouched ZIPs supplied by the app owner:

- `web-source/` contains the editable React + TypeScript + Vite source from the original source ZIP.
- `app/`, the Gradle files, Kotlin code, manifest, and launcher icons come from the original Replit Android Studio ZIP.

The original React UI source has not been redesigned. The Android project keeps the existing `AndroidReminders` JavaScript bridge (`setVacation`, `setShiftEnd`, `setBreak`) and the native reminder receivers.

## Rebuild the web UI after changing React source

Requirements: Node.js LTS with Corepack, internet access for the first dependency installation, and Android Studio/JDK setup as in the original README.

1. Open this folder in Android Studio.
2. Before building the APK for the first time, run `build-web.ps1` in PowerShell from this folder. If Windows blocks the script, run PowerShell with `-ExecutionPolicy Bypass -File .\build-web.ps1`.
3. The script installs the locked pnpm workspace dependencies, builds the original Vite app, and copies the generated static files into `app/src/main/assets/`.
4. In Android Studio, sync Gradle, then choose **Build → Build Bundle(s) / APK(s) → Build APK(s)**.

The Vite config now defaults to `BASE_PATH=/` and `PORT=4173`, so it can build outside Replit. Replit-only development overlay injection was removed from the Vite config; this does not change the app's React components or CSS.

## Important notes

- Do not edit the generated/minified files under `app/src/main/assets/` directly. Edit the readable files under `web-source/artifacts/overtime-calculator/src/`, then run `build-web.ps1` again.
- The first frontend build needs internet access to download npm dependencies. It may take a few minutes.
- The Android project currently declares `applicationId = "de.ueberstundenrechner.app"`, `versionCode = 1`, and `versionName = "1.0"`. Before publishing an update to an existing Play Store app, verify the application ID matches the Play Console app and set a version code greater than the currently published/tested build. Keep the original upload signing key; do not generate a new key for an update.
- This is a source project, not a prebuilt APK. The APK must be built and tested on your Windows/Android Studio setup.
