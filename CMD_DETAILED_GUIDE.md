# CMD GUIDE - JALANKAN GIT COMMANDS

## OVERVIEW
Panduan detail menjalankan Git commands di Windows Command Prompt (CMD) atau PowerShell.

---

## LANGKAH 1: BUKA COMMAND PROMPT

### **CARA 1: Windows + R**
1. Tekan **Windows Key + R**
2. Ketik `cmd` 
3. Tekan Enter
4. CMD akan terbuka

### **CARA 2: Start Menu**
1. Klik Start Menu
2. Ketik `cmd`
3. Klik "Command Prompt"
4. CMD akan terbuka

### **CARA 3: File Explorer**
1. Buka File Explorer
2. Navigasi ke `C:\Users\user\Downloads\DILAJU_ANDROID`
3. Klik address bar
4. Ketik `cmd`
5. Tekan Enter
6. CMD akan terbuka langsung di folder project

---

## LANGKAH 2: NAVIGASI KE FOLDER PROJECT

### **Jika CMD tidak langsung di folder project:**
```cmd
# Navigate ke folder Downloads
cd Downloads

# Navigate ke folder DILAJU_ANDROID
cd DILAJU_ANDROID

# Verifikasi lokasi
dir
```

### **Atau langsung:**
```cmd
cd C:\Users\user\Downloads\DILAJU_ANDROID
```

---

## LANGKAH 3: CONFIGURE GIT

### **Jalankan commands ini satu per satu:**

#### **3.1 Set Username**
```cmd
git config --global user.name "Your Name"
```
**Ganti "Your Name" dengan nama Anda**
Contoh: `git config --global user.name "Ahmad Wijaya"`

#### **3.2 Set Email**
```cmd
git config --global user.email "your-email@example.com"
```
**Ganti "your-email@example.com" dengan email Anda**
Contoh: `git config --global user.email "ahmad@gmail.com"`

---

## LANGKAH 4: INITIALIZE REPOSITORY

### **4.1 Initialize Git**
```cmd
git init
```
**Output yang diharapkan:**
```
Initialized empty Git repository in C:\Users\user\Downloads\DILAJU_ANDROID\.git\
```

---

## LANGKAH 5: ADD FILES TO GIT

### **5.1 Add All Files**
```cmd
git add .
```
**Tidak ada output jika berhasil**

### **5.2 Check Status**
```cmd
git status
```
**Output yang diharapkan:**
```
On branch master

No commits yet

Changes to be committed:
  (use "git rm --cached <file>..." to unstage)
        new file:   android/app/build.gradle
        new file:   android/app/src/main/AndroidManifest.xml
        new file:   lib/main.dart
        ... (semua files)
```

---

## LANGKAH 6: COMMIT FILES

### **6.1 Commit Changes**
```cmd
git commit -m "Initial commit: DILAJU Android App with Firebase integration"
```
**Output yang diharapkan:**
```
[master (root-commit) a1b2c3d] Initial commit: DILAJU Android App with Firebase integration
 42 files changed, 1234 insertions(+)
 create mode 100644 android/app/build.gradle
 create mode 100644 lib/main.dart
 ... (semua files)
```

---

## LANGKAH 7: CONNECT TO GITHUB

### **7.1 Add Remote Repository**
```cmd
git remote add origin https://github.com/USERNAME/DILAJU_ANDROID.git
```
**Ganti USERNAME dengan GitHub username Anda**
Contoh: `git remote add origin https://github.com/ahmadwijaya/DILAJU_ANDROID.git`

### **7.2 Check Remote**
```cmd
git remote -v
```
**Output yang diharapkan:**
```
origin  https://github.com/USERNAME/DILAJU_ANDROID.git (fetch)
origin  https://github.com/USERNAME/DILAJU_ANDROID.git (push)
```

---

## LANGKAH 8: PUSH TO GITHUB

### **8.1 Switch to Main Branch**
```cmd
git branch -M main
```

### **8.2 Push to GitHub**
```cmd
git push -u origin main
```

**Jika diminta username/password:**
- **Username**: GitHub username Anda
- **Password**: Personal Access Token (bukan password GitHub)

---

## LANGKAH 9: CREATE PERSONAL ACCESS TOKEN

### **9.1 Buka GitHub**
1. Login ke https://github.com
2. Klik profile picture (pojok kanan atas)
3. **Settings**

### **9.2 Developer Settings**
1. Scroll ke bawah
2. **Developer settings** (di sidebar kiri)
3. **Personal access tokens**
4. **Tokens (classic)**

### **9.3 Generate Token**
1. **Generate new token**
2. **Generate new token (classic)**
3. **Note**: `DILAJU Project`
4. **Expiration**: Pilih expiration date
5. **Scopes**: Centang **repo** (semua repo permissions)
6. **Generate token**
7. **Copy token** (simpan baik-baik)

---

## LANGKAH 10: FINAL PUSH WITH TOKEN

### **10.1 Push Again dengan Token**
```cmd
git push -u origin main
```

**Saat diminta password:**
- Username: GitHub username
- Password: Paste Personal Access Token

---

## LANGKAH 11: ADD DOCUMENTATION

### **11.1 Add README dan Documentation**
```cmd
git add README.md *.md *.json
```

### **11.2 Commit Documentation**
```cmd
git commit -m "Add comprehensive documentation"
```

### **11.3 Push Documentation**
```cmd
git push origin main
```

---

## LANGKAH 12: CREATE RELEASE

### **12.1 Create Tag**
```cmd
git tag -a v1.0.0 -m "Initial release"
```

### **12.2 Push Tag**
```cmd
git push origin v1.0.0
```

---

## TROUBLESHOOTING

### **Common Issues:**

#### **1. "git is not recognized"**
```cmd
# Install Git terlebih dahulu
# Download: https://git-scm.com/download/win
# Install dengan default settings
# Restart CMD
```

#### **2. "Permission denied"**
```cmd
# Gunakan Personal Access Token, bukan password
# Pastikan token memiliki scope "repo"
```

#### **3. "fatal: remote origin already exists"**
```cmd
# Remove remote lama
git remote remove origin
# Add remote baru
git remote add origin https://github.com/USERNAME/DILAJU_ANDROID.git
```

#### **4. "error: failed to push"**
```cmd
# Pull terlebih dahulu
git pull origin main
# Lalu push lagi
git push origin main
```

---

## FINAL RESULT

### **Repository Link Format:**
```
https://github.com/USERNAME/DILAJU_ANDROID
```

### **Link untuk Laporan:**
```
GitHub Repository: https://github.com/USERNAME/DILAJU_ANDROID
```

---

## QUICK REFERENCE

### **All Commands in Order:**
```cmd
cd C:\Users\user\Downloads\DILAJU_ANDROID
git config --global user.name "Your Name"
git config --global user.email "your-email@example.com"
git init
git add .
git commit -m "Initial commit: DILAJU Android App with Firebase integration"
git remote add origin https://github.com/USERNAME/DILAJU_ANDROID.git
git branch -M main
git push -u origin main
git add README.md *.md *.json
git commit -m "Add comprehensive documentation"
git push origin main
git tag -a v1.0.0 -m "Initial release"
git push origin v1.0.0
```

**Jalankan setiap command satu per satu, tunggu hingga selesai sebelum lanjut ke command berikutnya.**
