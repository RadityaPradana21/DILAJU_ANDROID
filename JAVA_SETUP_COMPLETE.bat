@echo off
cls
echo ========================================
echo    JAVA JDK SETUP - DILAJU Android App
echo ========================================
echo.

echo [STEP 1] CHECKING JAVA INSTALLATION...
java -version
if %errorlevel% neq 0 (
    echo.
    echo ERROR: Java JDK not installed!
    echo.
    echo Please install Java JDK from:
    echo 1. Oracle JDK: https://www.oracle.com/java/technologies/downloads/
    echo 2. OpenJDK: https://adoptium.net/
    echo.
    echo After installation, set environment variables:
    echo - JAVA_HOME: C:\Program Files\Java\jdk-17.x.x_x
    echo - PATH: Add %JAVA_HOME%\bin
    echo.
    pause
    exit /b 1
)

echo Java JDK is installed!
echo.

echo [STEP 2] CHECKING KEYTOOL...
keytool -help >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo ERROR: keytool not found in PATH!
    echo.
    echo Please set JAVA_HOME environment variable:
    echo 1. Right-click "This PC" → Properties → Advanced system settings
    echo 2. Click "Environment Variables"
    echo 3. In "System variables", click "New"
    echo 4. Variable name: JAVA_HOME
    echo 5. Variable value: C:\Program Files\Java\jdk-17.x.x_x
    echo 6. Click "OK"
    echo 7. In "System variables", find "Path" → Edit → New
    echo 8. Add: %%JAVA_HOME%%\bin
    echo 9. Click "OK" on all windows
    echo 10. Restart Command Prompt
    echo.
    pause
    exit /b 1
)

echo keytool is available!
echo.

echo [STEP 3] GENERATING SHA-1 KEY...
echo.
echo Method 1: Using debug keystore
keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android

if %errorlevel% neq 0 (
    echo.
    echo ERROR: Debug keystore not found!
    echo.
    echo Creating new debug keystore...
    keytool -genkey -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 -storepass android -keypass android
    echo.
    echo Now generating SHA-1 key...
    keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
)

echo.
echo ========================================
echo SHA-1 KEY GENERATION COMPLETED!
echo ========================================
echo.
echo Copy the SHA-1 certificate fingerprint above and add it to:
echo Firebase Console → Project Settings → Your apps → Android app
echo Click "Add SHA certificate fingerprint" → Paste SHA-1 → Save
echo.
echo After adding SHA-1 to Firebase, continue with:
echo 1. Setup Android Studio emulator
echo 2. flutter pub get
echo 3. flutter run -d pixel_4_xl
echo.
pause
