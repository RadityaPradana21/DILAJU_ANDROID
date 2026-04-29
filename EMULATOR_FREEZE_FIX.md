# 🔧 EMULATOR FREEZE FIX - DILAJU Android App

## 📋 OVERVIEW
Panduan lengkap untuk mengatasi emulator yang freeze/tidak responsif.

---

## 🚨 EMULATOR FREEZE SOLUTIONS

### 1. **FORCE CLOSE EMULATOR**
```cmd
# Kill all emulator processes
taskkill /f /im qemu-system-x86_64.exe
taskkill /f /im qemu-system-i386.exe
taskkill /f /im emulator.exe
```

### 2. **CLEAN EMULATOR DATA**
```cmd
# Wipe emulator data
flutter emulators --launch <emulator_name> --wipe-data
```

### 3. **COLD BOOT EMULATOR**
- Android Studio → Device Manager
- Pilih emulator → ⚙️ (Settings)
- Klik "Cold Boot Now"

### 4. **RESET EMULATOR**
- Delete emulator yang bermasalah
- Create new emulator dengan spec yang sama

---

## 🔧 ADVANCED FIXES

### **A. Increase Emulator RAM**
1. Android Studio → Device Manager
2. Pilih emulator → ⚙️ (Settings)
3. Advanced Settings
4. RAM: 2048 MB atau 4096 MB
5. Apply → Cold Boot

### **B. Enable Hardware Acceleration**
```cmd
# Check Intel HAXM
sc query intelhaxm

# Install Intel HAXM
cd C:\Users\<user>\AppData\Local\Android\Sdk\extras\intel\Hardware_Accelerated_Execution_Manager
intelhaxm-android.exe -v
```

### **C. Update Graphics Settings**
1. Android Studio → Device Manager
2. Emulator Settings → Advanced
3. Graphics: Hardware - GLES 2.0
4. Apply

---

## 📱 CREATE NEW EMULATOR

### **Recommended Settings:**
- **Device**: Pixel 4 XL
- **System**: Android 11.0 (API 30) atau Android 12.0 (API 31)
- **RAM**: 2048 MB
- **Internal Storage**: 2048 MB
- **Graphics**: Hardware - GLES 2.0
- **AVD Name**: pixel_4_xl

### **Steps:**
1. Android Studio → Tools → Device Manager
2. Create Device → Pixel 4 XL → Next
3. Select system image (download jika perlu)
4. Advanced Settings → Set RAM 2048 MB
5. Graphics: Hardware - GLES 2.0
6. Finish → Launch emulator

---

## 🎯 QUICK FIX COMMANDS

### **Reset Everything:**
```cmd
# Stop all emulators
adb devices | grep emulator | cut -f1 | xargs -I {} adb -s {} emu kill

# Clear ADB cache
adb kill-server
adb start-server

# Restart emulator
flutter emulators --launch pixel_4_xl
```

### **Check Emulator Status:**
```cmd
flutter devices
adb devices
```

---

## 🔍 TROUBLESHOOTING

### **Common Issues & Solutions:**

#### **1. Emulator Not Starting**
- Check Intel HAXM installed
- Increase RAM allocation
- Use Cold Boot

#### **2. Emulator Slow/Freeze**
- Enable hardware acceleration
- Increase RAM to 2048 MB
- Use Hardware graphics

#### **3. Build Failed Because Emulator**
- Close emulator completely
- Cold boot emulator
- Try physical device

#### **4. ADB Connection Issues**
```cmd
adb kill-server
adb start-server
adb devices
```

---

## 🚀 OPTIMAL SETTINGS

### **Best Performance:**
- **RAM**: 2048 MB minimum
- **Graphics**: Hardware - GLES 2.0
- **Storage**: 2048 MB minimum
- **Hardware Acceleration**: Intel HAXM enabled
- **System Image**: API 30 atau 31

### **If Still Freezing:**
1. Use physical Android device
2. Try different emulator (Pixel 3a)
3. Lower API level (API 29)
4. Increase RAM to 4096 MB

---

## 📞 NEXT STEPS

### **After Emulator Fixed:**
1. Set JAVA_HOME environment variable
2. Generate SHA-1 key
3. Setup Firebase Console
4. Run DILAJU app

### **Quick Test:**
```cmd
flutter devices
flutter run -t lib/main_user.dart
```

---

**DILAJU - Platform Belajar & Pelatihan Peraturan Berkendara**
🚗 #AmanBerkendara #TertibBerlaluLintas

*Emulator freeze issues resolved*
