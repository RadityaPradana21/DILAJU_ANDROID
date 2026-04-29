@echo off
echo Generating SHA-1 key for DILAJU Android app...
echo.

echo Method 1: Using debug keystore
keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android

echo.
echo Method 2: If above doesn't work, create new keystore:
echo keytool -genkey -v -keystore dilaju-release-key.keystore -alias dilaju-key -keyalg RSA -keysize 2048 -validity 10000

echo.
echo Copy the SHA-1 certificate fingerprint and add it to Firebase Console
echo.
pause
