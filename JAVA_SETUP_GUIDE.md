# 🔧 JAVA JDK SETUP GUIDE - DILAJU Android App

## 📋 OVERVIEW
Panduan untuk menginstall Java JDK yang diperlukan untuk menjalankan keytool dan generate SHA-1 key untuk Firebase.

---

## 🔥 LANGKAH 1: DOWNLOAD JAVA JDK

### 1.1 Download Java JDK
1. Buka browser: **https://www.oracle.com/java/technologies/downloads/**
2. Pilih versi **Java JDK 17** atau **Java JDK 21** (LTS versions)
3. Pilih **Windows x64 Installer**
4. Download installer

### 1.2 Alternative: OpenJDK
Jika Oracle JDK tidak bisa diakses, gunakan OpenJDK:
1. **https://adoptium.net/**
2. Download **Eclipse Temurin JDK 17** atau **JDK 21**
3. Pilih **Windows x64 Installer**

---

## 🔧 LANGKAH 2: INSTALL JAVA JDK

### 2.1 Installation Steps
1. Run installer yang sudah di-download
2. Follow installation wizard
3. Catat lokasi instalasi (biasanya: `C:\Program Files\Java\jdk-17.x.x_x`)
4. Complete installation

### 2.2 Verify Installation
Buka Command Prompt baru dan jalankan:
```cmd
java -version
javac -version
```

---

## 🎯 LANGKAH 3: SET ENVIRONMENT VARIABLES

### 3.1 Set JAVA_HOME
1. Klik kanan **This PC** → **Properties** → **Advanced system settings**
2. Klik **Environment Variables**
3. Di **System variables**, klik **New**
4. Variable name: `JAVA_HOME`
5. Variable value: `C:\Program Files\Java\jdk-17.x.x_x` (ganti dengan versi yang diinstall)

### 3.2 Update PATH
1. Di **System variables**, cari **Path**
2. Klik **Edit**
3. Klik **New**
4. Tambahkan: `%JAVA_HOME%\bin`
5. Klik **OK** pada semua windows

### 3.3 Verify PATH
Buka Command Prompt baru dan jalankan:
```cmd
echo %JAVA_HOME%
keytool
```

---

## 🔐 LANGKAH 4: GENERATE SHA-1 KEY

### 4.1 Generate SHA-1
Setelah Java JDK terinstall, buka Command Prompt sebagai Administrator dan jalankan:
```cmd
keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
```

### 4.2 Add SHA-1 to Firebase
1. Copy **SHA-1 certificate fingerprint** dari output
2. Firebase Console → Project Settings → Your apps → Android app
3. Click **"Add SHA certificate fingerprint"**
4. Paste SHA-1 → Click **"Save"**

---

## 🚀 LANGKAH 5: CONTINUE WITH DILAJU SETUP

Setelah SHA-1 key berhasil di-generate:
1. Lanjutkan ke step berikutnya di ULTIMATE_FINAL_GUIDE.md
2. Setup Android Studio emulator
3. Run aplikasi DILAJU

---

## 🔧 TROUBLESHOOTING

### 5.1 keytool masih tidak ditemukan
```cmd
# Cari lokasi keytool
where keytool

# Jika ditemukan, tambahkan ke PATH manual
set PATH=%PATH%;C:\Program Files\Java\jdk-17.x.x_x\bin
```

### 5.2 debug.keystore tidak ada
```cmd
# Buat debug keystore baru
keytool -genkey -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 -storepass android -keypass android
```

### 5.3 Permission denied
- Pastikan menjalankan Command Prompt sebagai Administrator
- Pastikan user memiliki akses ke folder .android

---

## 📞 SUPPORT

### Useful Links
- Oracle Java JDK: https://www.oracle.com/java/technologies/downloads/
- Eclipse Temurin (OpenJDK): https://adoptium.net/
- Java Documentation: https://docs.oracle.com/javase/

---

## 🎯 QUICK SUMMARY

### Steps:
1. Download Java JDK (Oracle atau OpenJDK)
2. Install Java JDK
3. Set JAVA_HOME environment variable
4. Add %JAVA_HOME%\bin to PATH
5. Verify installation dengan `keytool`
6. Generate SHA-1 key untuk Firebase
7. Continue dengan DILAJU setup

### Expected Time:
- Download: 5-10 menit
- Installation: 5 menit
- Configuration: 5 menit
- Total: ~15-20 menit

---

**Java JDK Setup Complete - Ready for Firebase SHA-1 Key Generation!**

---

**DILAJU - Platform Belajar & Pelatihan Peraturan Berkendara**
🚗 #AmanBerkendara #TertibBerlaluLintas
