# ƏFLATUN Mobile — starter project

This is the first source-code foundation for the Android app:
- Flutter mobile UI with a dark, cyan Əflatun identity
- text chat interface
- voice input using Android speech recognition
- spoken replies using Android text-to-speech
- optional connection to a small FastAPI backend
- no API keys embedded in the mobile app

## Requirements
- Flutter stable SDK
- Android Studio / Android SDK
- Python 3.10+ for the optional backend

## Run the mobile app
1. Install Flutter and Android Studio.
2. From this folder run:
   `cd mobile`
   `flutter create .`
   `flutter pub get`
   `flutter run`

If Flutter reports missing Android permissions, add the microphone permission shown in
`android/README-permissions.md` to `android/app/src/main/AndroidManifest.xml`.

## Run the backend
1. `cd backend`
2. Create a virtual environment and install:
   `pip install -r requirements.txt`
3. Set `OPENAI_API_KEY` in your environment.
4. Run:
   `uvicorn main:app --host 0.0.0.0 --port 8000`

For a physical phone, set the app's API URL to your PC's LAN IP address, e.g.
`http://192.168.1.20:8000`. Do not use `localhost` on the phone to reach your PC.

## Current scope
This is a starter prototype, not a finished APK. The app UI and local voice interaction
are scaffolded. The backend is a minimal secure server-side integration example.
The final Android APK must be built and tested with an Android SDK. Realtime voice,
Gemini routing, long-term memory, file tools, and Windows control are planned modules.
