# ƏFLATUN Mobile — Android APK build package

## Why there is no APK in this package
The current build environment does not contain Flutter or the Android SDK and cannot
reach Google's Android build downloads. Therefore an APK cannot be compiled or tested
inside this session. This package includes a GitHub Actions workflow that builds the APK
on GitHub's Android-capable runner.

## Build the APK on GitHub
1. Create a new empty repository on https://github.com.
2. Upload the contents of this folder to the repository (keep the `.github` folder).
3. Open the repository's **Actions** tab.
4. Select **Build ƏFLATUN Android APK** and press **Run workflow**.
5. Wait for the workflow to finish successfully.
6. Open the completed workflow run and download the artifact named
   `eflatun-mobile-release-apk`. It contains `app-release.apk`.
7. Transfer the APK to your Android phone and install it. Android may ask you to allow
   installation from that source.

## Important
- This is an initial prototype, not the complete autonomous assistant described in the plan.
- The mobile app includes the UI, Android speech recognition, and text-to-speech.
- AI chat requires the Python backend in `backend/` to be deployed on a computer/server
  and the app's server URL to be configured in Settings.
- Never put an OpenAI or Gemini API key in the APK. Keep keys on the backend.
- Before distributing publicly, restrict CORS, add authentication, and configure HTTPS.
