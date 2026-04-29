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
- [GitHub Setup Guide](GITHUB_SETUP_GUIDE.md)

## License
MIT License

## Authors
- Developer Name
- Email: your-email@example.com
