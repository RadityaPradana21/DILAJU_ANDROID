# DILAJU - Aplikasi Belajar & Pelatihan Peraturan Berkendara

## 🚗 Tentang Aplikasi

DILAJU adalah aplikasi mobile pembelajaran dan pelatihan mengenai peraturan berkendara yang aman dan tertib di jalan raya. Aplikasi ini dirancang untuk membantu pengguna memahami etika berkendara, aturan lalu lintas, dan keselamatan dalam bertransportasi.

## ✨ Fitur Utama

### 📚 **Modul Pembelajaran**
- **7 Modul Komprehensif** dengan materi terstruktur
- **3 Status Pembelajaran**:
  - 🔵 Belum Dipelajari (Biru/Putih)
  - 🟡 Sedang Dipelajari (Kuning)  
  - 🟢 Selesai Dipelajari (Hijau)
- **Materi Interaktif** dengan konten pembelajaran yang mudah dipahami

### 🎯 **Sistem Quiz**
- **10 Soal per Modul** dengan pilihan ganda
- **Sistem Nyawa**: 3 nyawa untuk setiap sesi quiz
- **Skor Poin**: +10 poin untuk jawaban benar, -1 nyawa untuk jawaban salah
- **Game Over Screen**: Tampilan merah dengan emoji hati patah 💔
- **Success Screen**: Tampilan hijau dengan pesan "Yeay anda berhasil" 🎉
- **Riwayat Quiz**: Melihat hasil dan statistik pembelajaran

### 🏆 **Leaderboard**
- **Top 10 Pengguna** dengan skor tertinggi
- **Update Real-time** saat menyelesaikan quiz
- **Data Dummy** dengan 10 pengguna random untuk demonstrasi

### 👤 **Profil Pengguna**
- **Profile Lengkap**: Nama, email, telepon, alamat
- **Edit Profile**: Update informasi pribadi
- **Statistik**: Total poin, quiz selesai, dll.
- **Google Sign-In**: Integrasi autentikasi Google

### 🎁 **Sistem Reward**
- **Hadiah Virtual**: Voucher, merchandise, dll.
- **Poin Redeem**: Tukar poin dengan hadiah
- **Admin CRUD**: Kelola hadiah dan stok

### 🛠️ **Admin Panel**
- **Manajemen Modul**: Tambah, edit, hapus modul pembelajaran
- **Manajemen Materi**: Kelola konten pembelajaran
- **Manajemen Reward**: Atur hadiah dan poin
- **Generate Data**: Buat data dummy dengan satu klik

## 🔧 **Teknologi yang Digunakan**

### **Frontend**
- **Flutter 3.0+**: Framework cross-platform
- **Dart**: Bahasa pemrograman utama
- **Material Design**: UI/UX modern dan intuitif

### **Backend & Database**
- **Firebase Authentication**: Sistem login/register
- **Cloud Firestore**: Database real-time NoSQL
- **Google Sign-In**: Autentikasi OAuth

### **Dependencies**
- `google_fonts`: Typography modern
- `shared_preferences`: Penyimpanan lokal
- `audioplayers**: Audio background
- `cached_network_image`: Optimasi gambar
- `image_picker`: Upload foto profil
- `url_launcher`: Link eksternal

## 🚀 **Instalasi & Setup**

### **Prerequisites**
- Flutter SDK 3.0+
- Android Studio / VS Code
- Firebase Project
- Google Services Configuration

### **Langkah-langkah**

1. **Clone Repository**
```bash
git clone <repository-url>
cd DILAJU_ANDROID
```

2. **Install Dependencies**
```bash
flutter pub get
```

3. **Firebase Setup**
- Buat project di [Firebase Console](https://console.firebase.google.com/)
- Tambah Android App dengan package name `com.example.dilaju`
- Download `google-services.json`
- Letakkan di `android/app/google-services.json`

4. **Google Sign-In Setup**
- Aktifkan Google Sign-In di Firebase Authentication
- Generate SHA-1 key:
```bash
cd android
./gradlew signingReport
```
- Tambah SHA-1 di Firebase Console

5. **Run Application**
```bash
flutter run
```

## 📱 **Panduan Penggunaan**

### **Pertama Kali**
1. Buka aplikasi DILAJU
2. Klik "Buat Data Dummy" jika database kosong
3. Login dengan Google atau Email/Password

### **Belajar**
1. Pilih modul dari menu utama
2. Baca materi yang tersedia
3. Klik "Ayo Mulai Quiz" untuk menguji pemahaman
4. Jawab 10 soal dengan hati-hati (3 nyawa)
5. Dapatkan poin dan naikkan peringkat

### **Admin**
1. Login sebagai Admin (DILAMIN)
2. Kelola modul dan materi
3. Atur reward dan hadiah
4. Monitor pengguna dan leaderboard

## 🎨 **UI/UX Design**

### **Color Scheme**
- **Primary**: `#14AFE8` (Biru DILAJU)
- **Success**: `#4CAF50` (Hijau)
- **Warning**: `#FFC107` (Kuning)
- **Error**: `#F44336` (Merah)
- **Neutral**: `#F5F5F5` (Abu-abu)

### **Typography**
- **Heading**: Google Fonts (Roboto/Montserrat)
- **Body**: System Fonts (San Francisco/Roboto)
- **Button**: FontWeight.w600

### **Components**
- **Cards**: Elevation 4, BorderRadius 12
- **Buttons**: BorderRadius 12, Padding 16
- **Inputs**: OutlineInputBorder, focused border
- **Loading**: CircularProgressIndicator

## 🔍 **Troubleshooting**

### **Google Sign-In Error 12500**
```bash
# Pastikan SHA-1 terdaftar di Firebase
cd android
./gradlew signingReport

# Tambah SHA-1 di Firebase Console
# Settings > Project settings > Your apps > Android apps
```

### **Firebase Connection Error**
- Pastikan `google-services.json` ada di `android/app/`
- Cek internet connection
- Restart aplikasi

### **Build Error**
```bash
# Clean build
flutter clean
flutter pub get
flutter run
```

## 📊 **Database Structure**

### **Collections**
- `users`: Data pengguna
- `modules`: Modul pembelajaran
- `materials`: Materi dalam modul
- `quizzes`: Soal quiz
- `quizResults`: Hasil quiz
- `leaderboard`: Peringkat pengguna
- `rewards`: Hadiah dan reward

### **Data Flow**
1. User login → Create user document
2. Start quiz → Create quiz session
3. Answer question → Update session
4. Complete quiz → Save result & update leaderboard

## 🚀 **Optimization untuk Publikasi**

### **Performance**
- ✅ Lazy loading untuk gambar
- ✅ Cached network images
- ✅ Efficient state management
- ✅ Optimized database queries

### **Security**
- ✅ Firebase Authentication
- ✅ Input validation
- ✅ Error handling
- ✅ Data sanitization

### **User Experience**
- ✅ Smooth animations
- ✅ Loading states
- ✅ Error messages
- ✅ Offline support planning

### **App Store Ready**
- ✅ App icon dan splash screen
- ✅ App name dan package name
- ✅ Version management
- ✅ Permissions minimal

## 🔄 **Update & Maintenance**

### **Regular Updates**
- Update dependencies
- Security patches
- Bug fixes
- New features

### **Monitoring**
- Crash analytics
- Performance metrics
- User feedback
- Usage statistics

## 📞 **Support**

Untuk bantuan teknikal atau pertanyaan:
- Email: support@dilaju.com
- Documentation: [Wiki](https://github.com/dilaju/docs)
- Issues: [GitHub Issues](https://github.com/dilaju/issues)

## 📄 **License**

© 2024 DILAJU - Platform Belajar & Pelatihan Peraturan Berkendara

---

**DILAJU - #AmanBerkendara #TertibBerlaluLintas**
