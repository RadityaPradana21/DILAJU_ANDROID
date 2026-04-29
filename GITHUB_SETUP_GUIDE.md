# GITHUB SETUP GUIDE - DILAJU Android Project

## OVERVIEW
Panduan lengkap untuk upload project DILAJU_ANDROID ke GitHub sampai mendapatkan repository link untuk laporan.

---

## LANGKAH 1: PREPARE PROJECT

### 1.1 Clean Project
```cmd
# Navigate ke project directory
cd C:\Users\user\Downloads\DILAJU_ANDROID

# Clean build files
flutter clean
flutter pub get

# Remove sensitive files (jika ada)
# Hanya jika ada API keys atau credentials
```

### 1.2 Create .gitignore
Buka Command Prompt di project directory:
```cmd
echo # Flutter > .gitignore
echo *.dart_tool >> .gitignore
echo .flutter-plugins >> .gitignore
echo .flutter-plugins-dependencies >> .gitignore
echo .packages >> .gitignore
echo .pub-cache/ >> .gitignore
echo .pub/ >> .gitignore
echo build/ >> .gitignore
echo android/app/build/ >> .gitignore
echo android/build/ >> .gitignore
echo android/local.properties >> .gitignore
echo android/.gradle/ >> .gitignore
echo ios/Pods/ >> .gitignore
echo ios/.symlinks/ >> .gitignore
echo ios/build/ >> .gitignore
echo *.ipa >> .gitignore
echo *.dSYM.zip >> .gitignore
echo *.xcarchive >> .gitignore
echo *.orig.* >> .gitignore
echo .DS_Store >> .gitignore
echo Thumbs.db >> .gitignore
echo google-services.json >> .gitignore
echo .env >> .gitignore
echo *.log >> .gitignore
echo .vscode/ >> .gitignore
echo .idea/ >> .gitignore
```

---

## LANGKAH 2: SETUP GITHUB REPOSITORY

### 2.1 Create GitHub Account
1. Buka https://github.com
2. Sign up atau login
3. Verify email (jika baru)

### 2.2 Create New Repository
1. Klik **"New"** di pojok kanan atas
2. **Repository name**: `DILAJU_ANDROID`
3. **Description**: `Platform Belajar & Pelatihan Peraturan Berkendara - Flutter App dengan Firebase Integration`
4. **Visibility**: Public
5. **Add a README file**: Centang
6. **Add .gitignore**: Pilih "Flutter"
7. **Choose a license**: Pilih "MIT License"
8. Klik **"Create repository"**

---

## LANGKAH 3: SETUP GIT LOCALLY

### 3.1 Install Git (jika belum)
- Download: https://git-scm.com/download/win
- Install dengan default settings

### 3.2 Configure Git
Buka Command Prompt:
```cmd
git config --global user.name "Your Name"
git config --global user.email "your-email@example.com"
```

### 3.3 Initialize Local Repository
```cmd
cd C:\Users\user\Downloads\DILAJU_ANDROID
git init
```

---

## LANGKAH 4: ADD FILES TO GIT

### 4.1 Add All Files
```cmd
git add .
```

### 4.2 Commit Initial Files
```cmd
git commit -m "Initial commit: DILAJU Android App with Firebase integration"
```

---

## LANGKAH 5: CONNECT TO GITHUB

### 5.1 Add Remote Repository
```cmd
# Ganti USERNAME dengan GitHub username Anda
git remote add origin https://github.com/USERNAME/DILAJU_ANDROID.git
```

### 5.2 Push to GitHub
```cmd
git branch -M main
git push -u origin main
```

**Jika diminta username/password:**
- Username: GitHub username
- Password: GitHub Personal Access Token (bukan password)

---

## LANGKAH 6: CREATE PERSONAL ACCESS TOKEN

### 6.1 Generate Token
1. GitHub profile Settings
2. Developer settings
3. Personal access tokens
4. Generate new token
5. Scopes: Centang "repo"
6. Generate token
7. Copy token (simpan baik-baik)

### 6.2 Use Token for Push
```cmd
# Saat diminta password, masukkan token
git push -u origin main
```

---

## LANGKAH 7: CREATE README.MD

### 7.1 Edit README.md
Buka file README.md dan tambahkan:

```markdown
# DILAJU Android App

Platform Belajar & Pelatihan Peraturan Berkendara - Flutter App dengan Firebase Integration

## Features
- User Authentication (Email & Google Sign-In)
- 7 Learning Modules dengan 35 Materials
- Interactive Quiz System dengan 10 soal per module
- Real-time Leaderboard
- Reward System dengan Point Redemption
- Admin Dashboard untuk CRUD Operations
- Progress Tracking per User
- Material Read Status Tracking

## Tech Stack
- **Frontend**: Flutter
- **Backend**: Firebase (Firestore, Authentication)
- **Database**: Firestore dengan proper relations
- **Authentication**: Firebase Auth (Email/Password + Google Sign-In)

## Database Structure
- **users**: User profiles dan roles
- **modules**: Learning modules (7 modules)
- **materials**: Learning materials dengan quiz (35 materials)
- **rewards**: Reward system
- **leaderboard**: Period-based leaderboard
- **user_modules**: Junction table untuk progress tracking
- **user_materials**: Junction table untuk read status
- **user_rewards**: Junction table untuk redemption history
- **quiz_results**: Quiz attempt logging

## Installation

### Prerequisites
- Flutter SDK
- Android Studio
- Java JDK 17+
- Firebase Account

### Setup
1. Clone repository
2. Run `flutter pub get`
3. Setup Firebase project
4. Add `google-services.json` ke `android/app/`
5. Run `flutter run`

## Firebase Setup
1. Create Firebase project
2. Enable Authentication (Email/Password + Google)
3. Enable Firestore Database
4. Add Android app (package: com.example.dilaju)
5. Add SHA-1 key
6. Download `google-services.json`

## Screenshots
*(Add screenshots setelah aplikasi dijalankan)*

## Documentation
- [Database Structure](DILAJU_DATABASE_STRUCTURE_DBML.md)
- [Firebase Import Data](dilaju_database_import_dbml.json)
- [Project Documentation](PROJECT_COMPLETE_DOCUMENTATION.md)

## License
MIT License

## Authors
- Developer Name
- Email: your-email@example.com
```

---

## LANGKAH 8: UPDATE REPOSITORY

### 8.1 Add README Changes
```cmd
git add README.md
git commit -m "Add comprehensive README documentation"
git push origin main
```

### 8.2 Add Documentation Files
```cmd
git add *.md
git add *.json
git commit -m "Add project documentation and database structure"
git push origin main
```

---

## LANGKAH 9: GET REPOSITORY LINK

### 9.1 Repository URL Format
```
https://github.com/USERNAME/DILAJU_ANDROID
```

### 9.2 Copy Link untuk Laporan
1. Buka repository di browser
2. Copy URL dari address bar
3. Format untuk laporan:
   ```
   Repository URL: https://github.com/USERNAME/DILAJU_ANDROID
   ```

---

## LANGKAH 10: OPTIONAL - ADD TAGS

### 10.1 Create Version Tags
```cmd
git tag -a v1.0.0 -m "Initial release with complete features"
git push origin v1.0.0
```

### 10.2 Create Release
1. GitHub repository
2. Releases tab
3. Create a new release
4. Tag: v1.0.0
5. Title: "DILAJU Android v1.0.0"
6. Description: Add project description
7. Publish release

---

## TROUBLESHOOTING

### Common Issues:
1. **Authentication Failed**: Gunakan Personal Access Token
2. **Push Rejected**: Pull terlebih dahulu (`git pull origin main`)
3. **Large Files**: Gunakan Git LFS untuk files > 100MB
4. **Network Issues**: Cek internet connection dan firewall

### Git Commands Cheat Sheet:
```cmd
# Check status
git status

# Add specific file
git add filename

# Commit changes
git commit -m "Message"

# Push changes
git push origin main

# Pull changes
git pull origin main

# Check remote
git remote -v

# Check branches
git branch
```

---

## FINAL RESULT

### Setelah selesai:
1. Repository URL: `https://github.com/USERNAME/DILAJU_ANDROID`
2. README lengkap dengan dokumentasi
3. Semua source code terupload
4. Documentation files terinclude
5. Database structure documentation
6. Siap untuk ditampilkan di laporan

### Link untuk Laporan:
```
GitHub Repository: https://github.com/USERNAME/DILAJU_ANDROID
```

**Project DILAJU Android siap di-share ke GitHub!**
