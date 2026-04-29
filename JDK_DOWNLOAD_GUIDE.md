# 🔧 JAVA JDK DOWNLOAD GUIDE - DILAJU

## 📍 LANGKAH-LANGKAH DOWNLOAD JAVA JDK

### 1. Buka Website
- **URL**: https://adoptium.net/
- Klik tombol **"Download"** di pojok kanan atas

### 2. Pilih Versi Java
- Scroll ke bawah ke **"Available Versions"**
- Pilih **"Temurin JDK 17"** atau **"Temurin JDK 21"**
- Klik tombol **"Download"** di sebelah versi yang dipilih

### 3. Pilih Platform
- Di halaman download, cari **"Windows"**
- Pilih **"x64 Installer"** (bukan x86 atau ARM)
- Klik tombol **"Download"** merah

### 4. Install
- Run installer yang didownload
- Follow wizard installation
- Catat lokasi install (biasanya: `C:\Program Files\Eclipse Adoptium\jdk-17.x.x`)

## 🔧 SET ENVIRONMENT VARIABLES

### 1. JAVA_HOME
- Windows Key + R → `sysdm.cpl`
- Advanced → Environment Variables
- System variables → New
- Variable name: `JAVA_HOME`
- Variable value: `C:\Program Files\Eclipse Adoptium\jdk-17.x.x`

### 2. PATH
- Cari "Path" → Edit → New
- Tambahkan: `%JAVA_HOME%\bin`

## ✅ VERIFICATION
Buka Command Prompt baru:
```cmd
java -version
javac -version
keytool
```

## 🎯 NEXT STEPS
Setelah Java JDK terinstall:
1. Generate SHA-1 key
2. Setup Firebase Console
3. Run DILAJU app
