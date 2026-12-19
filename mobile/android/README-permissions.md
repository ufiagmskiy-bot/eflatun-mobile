# Android microphone permission

After running `flutter create .` inside `mobile`, open:
`android/app/src/main/AndroidManifest.xml`

Add this directly under the `<manifest>` element:

```xml
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.INTERNET" />
```

The speech_to_text plugin may require additional Android configuration depending on
the Flutter/plugin version. Follow the plugin's current Android setup guide if Gradle
requests it.
