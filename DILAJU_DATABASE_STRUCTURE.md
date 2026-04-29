# DATABASE STRUCTURE - DILAJU Android App

## OVERVIEW
Struktur database lengkap untuk aplikasi DILAJU dengan relasi dan dummy data.

---

## COLLECTIONS & STRUCTURE

### 1. `users` Collection
**Primary Key**: `uid` (Firebase Auth UID)

#### Schema:
```json
{
  "uid": "string (Firebase Auth UID)",
  "name": "string",
  "email": "string",
  "photoUrl": "string (optional)",
  "role": "string (user|admin)",
  "totalPoints": "number",
  "quizzesCompleted": "number",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

#### Dummy Data:
```json
{
  "users": [
    {
      "uid": "admin_001",
      "name": "Admin DILAJU",
      "email": "admin@dilaju.com",
      "photoUrl": "https://example.com/admin.jpg",
      "role": "admin",
      "totalPoints": 0,
      "quizzesCompleted": 0,
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "uid": "user_001",
      "name": "Ahmad Wijaya",
      "email": "ahmad@gmail.com",
      "photoUrl": "https://example.com/user1.jpg",
      "role": "user",
      "totalPoints": 150,
      "quizzesCompleted": 5,
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "uid": "user_002",
      "name": "Siti Nurhaliza",
      "email": "siti@gmail.com",
      "photoUrl": "https://example.com/user2.jpg",
      "role": "user",
      "totalPoints": 280,
      "quizzesCompleted": 9,
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    }
  ]
}
```

---

### 2. `modules` Collection
**Primary Key**: Auto-generated Document ID

#### Schema:
```json
{
  "title": "string",
  "subtitle": "string",
  "order": "number",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

#### Dummy Data:
```json
{
  "modules": [
    {
      "title": "Pengetahuan Dasar Lalu Lintas",
      "subtitle": "Konsep rambu, marka, dan perilaku aman",
      "order": 0,
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "title": "Rambu Lalu Lintas & Marka Jalan",
      "subtitle": "Rambu larangan, perintah, dan penunjuk",
      "order": 1,
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "title": "Prioritas & Persimpangan",
      "subtitle": "Aturan prioritas kendaraan di konflik jalur",
      "order": 2,
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "title": "Kondisi/Cuaca Khusus",
      "subtitle": "Teknik aman saat hujan, malam, dan kabut",
      "order": 3,
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "title": "Keselamatan Berkendara",
      "subtitle": "Defensive driving dan manajemen risiko",
      "order": 4,
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "title": "Hukum & Sanksi",
      "subtitle": "Pelanggaran, denda, serta etika hukum berkendara",
      "order": 5,
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "title": "Etika Berkendara & Komunitas",
      "subtitle": "Sikap saling menghormati dan budaya tertib",
      "order": 6,
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    }
  ]
}
```

---

### 3. `materials` (Subcollection of `modules`)
**Primary Key**: Auto-generated Document ID
**Parent**: `modules/{moduleId}`

#### Schema:
```json
{
  "title": "string",
  "content": "string",
  "quizQuestion": "string",
  "quizOptions": "array[string]",
  "quizCorrectIndex": "number",
  "order": "number",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

#### Dummy Data (per module):
```json
{
  "materials": [
    {
      "title": "Materi 1: Pengenalan Dasar",
      "content": "Lalu lintas adalah sistem pergerakan kendaraan, pejalan kaki, dan pengguna jalan lainnya di jalan raya. Tujuannya adalah untuk menciptakan ketertiban, keselamatan, dan kelancaran dalam berlalu lintas.",
      "quizQuestion": "Apa tujuan utama dari aturan lalu lintas?",
      "quizOptions": [
        "Menciptakan ketertiban, keselamatan, dan kelancaran",
        "Mempercepat perjalanan kendaraan",
        "Mengurangi jumlah kendaraan di jalan",
        "Memudahkan polisi mengatur lalu lintas"
      ],
      "quizCorrectIndex": 0,
      "order": 0,
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "title": "Materi 2: Jenis Rambu Lalu Lintas",
      "content": "Rambu lalu lintas dibagi menjadi 3 kategori utama: rambu peringatan (berbentuk segitiga), rambu larangan (lingkaran dengan garis diagonal), dan rambu perintah/perintah (bulat atau persegi).",
      "quizQuestion": "Apa bentuk dari rambu peringatan?",
      "quizOptions": [
        "Segitiga",
        "Lingkaran",
        "Persegi",
        "Segi delapan"
      ],
      "quizCorrectIndex": 0,
      "order": 1,
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "title": "Materi 3: Marka Jalan",
      "content": "Marka jalan adalah tanda yang berada di permukaan jalan atau di atas permukaan jalan yang meliputi peralatan atau tanda yang membentuk garis membujur, garis melintang, garis serong, garis zig-zag, dan lainnya.",
      "quizQuestion": "Marka jalan putih putus-putus artinya?",
      "quizOptions": [
        "Dilarang mendahului",
        "Boleh mendahului",
        "Harus berhenti",
        "Area pejalan kaki"
      ],
      "quizCorrectIndex": 1,
      "order": 2,
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "title": "Materi 4: Safety Driving",
      "content": "Safety driving adalah teknik mengemudi yang aman dengan memperhatikan kondisi jalan, cuaca, dan pengguna jalan lainnya. Prinsip utama adalah defensive driving - selalu siap mengantisipasi bahaya.",
      "quizQuestion": "Apa prinsip utama dari safety driving?",
      "quizOptions": [
        "Kecepatan tinggi",
        "Defensive driving",
        "Menghindari semua kendaraan",
        "Fokus pada GPS"
      ],
      "quizCorrectIndex": 1,
      "order": 3,
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "title": "Materi 5: Etika Berkendara",
      "content": "Etika berkendara mencakup sikap saling menghormati, memberikan prioritas pada pejalan kaki, tidak menggunakan klakson secara berlebihan, dan mematuhi aturan lalu lintas dengan kesadaran penuh.",
      "quizQuestion": "Sikap yang benar saat di persimpangan?",
      "quizOptions": [
        "Menerobos lampu merah",
        "Menunggu lampu hijau",
        "Menggunakan klakson terus-menerus",
        "Mendahului dari kiri"
      ],
      "quizCorrectIndex": 1,
      "order": 4,
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    }
  ]
}
```

---

### 4. `rewards` Collection
**Primary Key**: Auto-generated Document ID

#### Schema:
```json
{
  "name": "string",
  "description": "string",
  "points": "number",
  "stock": "number",
  "imageUrl": "string (optional)",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

#### Dummy Data:
```json
{
  "rewards": [
    {
      "name": "Voucher Belanja 50K",
      "description": "Voucher belanja senilai Rp 50.000 untuk toko mitra DILAJU",
      "points": 500,
      "stock": 10,
      "imageUrl": "https://example.com/voucher50k.jpg",
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "name": "Voucher Belanja 100K",
      "description": "Voucher belanja senilai Rp 100.000 untuk toko mitra DILAJU",
      "points": 1000,
      "stock": 5,
      "imageUrl": "https://example.com/voucher100k.jpg",
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "name": "E-Toll 25K",
      "description": "Saldo E-Toll senilai Rp 25.000",
      "points": 750,
      "stock": 15,
      "imageUrl": "https://example.com/etoll25k.jpg",
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "name": "E-Toll 50K",
      "description": "Saldo E-Toll senilai Rp 50.000",
      "points": 1500,
      "stock": 8,
      "imageUrl": "https://example.com/etoll50k.jpg",
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "name": "Helm Safety Standard",
      "description": "Helm dengan standar SNI untuk keselamatan berkendara",
      "points": 2000,
      "stock": 3,
      "imageUrl": "https://example.com/helm.jpg",
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "name": "Jaket Safety",
      "description": "Jaket safety dengan reflektor untuk berkendara malam",
      "points": 2500,
      "stock": 2,
      "imageUrl": "https://example.com/jaket.jpg",
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    }
  ]
}
```

---

### 5. `leaderboard` Collection
**Primary Key**: `userId` (Firebase Auth UID)

#### Schema:
```json
{
  "userId": "string (Firebase Auth UID)",
  "name": "string",
  "score": "number",
  "updatedAt": "timestamp"
}
```

#### Dummy Data:
```json
{
  "leaderboard": [
    {
      "userId": "user_002",
      "name": "Siti Nurhaliza",
      "score": 280,
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "userId": "user_001",
      "name": "Ahmad Wijaya",
      "score": 150,
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "userId": "user_003",
      "name": "Budi Santoso",
      "score": 320,
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "userId": "user_004",
      "name": "Diana Putri",
      "score": 195,
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "userId": "user_005",
      "name": "Eko Prasetyo",
      "score": 410,
      "updatedAt": "2024-01-01T00:00:00Z"
    }
  ]
}
```

---

### 6. `quizResults` Collection
**Primary Key**: Auto-generated Document ID

#### Schema:
```json
{
  "userId": "string (Firebase Auth UID)",
  "moduleId": "string",
  "materialId": "string",
  "selectedIndex": "number",
  "correctIndex": "number",
  "gain": "number",
  "createdAt": "timestamp"
}
```

#### Dummy Data:
```json
{
  "quizResults": [
    {
      "userId": "user_001",
      "moduleId": "module_0",
      "materialId": "mat_0_0",
      "selectedIndex": 0,
      "correctIndex": 0,
      "gain": 30,
      "createdAt": "2024-01-01T00:00:00Z"
    },
    {
      "userId": "user_001",
      "moduleId": "module_0",
      "materialId": "mat_0_1",
      "selectedIndex": 2,
      "correctIndex": 0,
      "gain": 5,
      "createdAt": "2024-01-01T00:00:00Z"
    },
    {
      "userId": "user_002",
      "moduleId": "module_1",
      "materialId": "mat_1_0",
      "selectedIndex": 0,
      "correctIndex": 0,
      "gain": 30,
      "createdAt": "2024-01-01T00:00:00Z"
    }
  ]
}
```

---

## DATABASE RELATIONS

### Visual Relations:
```
users (uid) 1:N quizResults (userId)
users (uid) 1:1 leaderboard (userId)
modules 1:N materials (subcollection)
modules 1:N quizResults (moduleId)
materials 1:N quizResults (materialId)
rewards (standalone)
```

### Key Relationships:
1. **Users to QuizResults**: One user can have many quiz results
2. **Users to Leaderboard**: One user has one leaderboard entry
3. **Modules to Materials**: One module has many materials
4. **QuizResults**: Links users, modules, and materials together

---

## AUTO-SEEDING IMPLEMENTATION

### Cara Paling Cepat: Automatic Seeding
Aplikasi DILAJU sudah memiliki fungsi `seedDemoLearningContent()` di `AppController` yang akan otomatis membuat dummy data saat pertama kali dijalankan.

### Cara Manual: Firebase Console
1. Buka Firebase Console
2. Firestore Database
3. Create collections dan documents sesuai struktur di atas
4. Copy-paste dummy data

### Cara Import: File JSON
Gunakan file `dilaju_database_import.json` untuk import ke Firebase Console.

---

## NEXT STEPS

1. **Automatic Seeding**: Jalankan aplikasi, data akan otomatis dibuat
2. **Manual Setup**: Tambahkan data melalui Firebase Console
3. **Import**: Gunakan file JSON untuk import batch

**Rekomendasi**: Gunakan automatic seeding - cara tercepat dan paling mudah!
