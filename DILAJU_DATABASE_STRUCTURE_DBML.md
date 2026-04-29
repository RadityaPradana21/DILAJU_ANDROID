# DATABASE STRUCTURE DILAJU - DBML OPTIMIZED

## OVERVIEW
Struktur database lengkap DILAJU dengan relasi proper sesuai DBML standard, lengkap dengan junction tables untuk many-to-many relationships.

---

## DBML SCHEMA

```dbml
// Database Schema DILAJU - Relational Optimized

Table users {
  uid string [pk]
  name string
  email string
  photoUrl string
  role string
  totalPoints int
  quizzesCompleted int
  createdAt datetime
}

Table modules {
  id string [pk] // e.g., "module_0"
  title string
  subtitle string
  order int
}

Table materials {
  id string [pk] // e.g., "mat_0_0"
  moduleId string [ref: > modules.id] // One-to-Many: Modul ke Materials
  title string
  content text
  quizQuestion string
  quizCorrectIndex int
}

Table rewards {
  id int [pk, increment]
  name string
  points int
  stock int
}

Table leaderboard {
  id int [pk]
  period string // e.g., "Weekly-April-2026"
  updatedAt datetime
}

// --- MANY TO MANY JUNCTION TABLES ---

// Many-to-Many: User ke Modul (Tracking progress modul per user)
Table user_modules {
  userId string [ref: > users.uid]
  moduleId string [ref: > modules.id]
  status string // "In Progress", "Completed"
  primary key (userId, moduleId)
}

// Many-to-Many: User ke Materials (Tracking read status per material)
Table user_materials {
  userId string [ref: > users.uid]
  materialId string [ref: > materials.id]
  isRead boolean
  primary key (userId, materialId)
}

// Many-to-Many: User ke Reward (Redemption History)
Table user_rewards {
  userId string [ref: > users.uid]
  rewardId int [ref: > rewards.id]
  redeemedAt datetime
  status string // "Pending", "Verified"
  primary key (userId, rewardId, redeemedAt)
}

// Many-to-Many: User ke Quiz Result (Log percobaan kuis)
// Note: Secara teknis quiz_results bertindak sebagai tabel perantara
Table quiz_results {
  id int [pk, increment]
  userId string [ref: > users.uid] // Many-to-Many (via this table)
  moduleId string [ref: > modules.id] // One-to-Many: Modul ke Quiz Result
  materialId string [ref: > materials.id] // One-to-Many: Materials ke Quiz Result
  selectedIndex int
  correctIndex int
  gain int
  createdAt datetime
}

// --- ONE TO MANY RELATIONSHIPS ---

// One-to-Many: Leaderboard ke User (Satu periode leaderboard berisi banyak user)
Ref: leaderboard.id < users.uid
```

---

## FIRESTORE IMPLEMENTATION

### 1. `users` Collection
**Document ID**: `uid` (Firebase Auth UID)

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

### 2. `modules` Collection
**Document ID**: Auto-generated (e.g., "module_0")

```json
{
  "title": "string",
  "subtitle": "string",
  "order": "number",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### 3. `materials` Collection
**Document ID**: Auto-generated (e.g., "mat_0_0")

```json
{
  "moduleId": "string (references modules.id)",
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

### 4. `rewards` Collection
**Document ID**: Auto-generated numeric ID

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

### 5. `leaderboard` Collection
**Document ID**: Auto-generated numeric ID

```json
{
  "period": "string (e.g., 'Weekly-April-2026')",
  "updatedAt": "timestamp"
}
```

---

## JUNCTION TABLES IMPLEMENTATION

### 6. `user_modules` Collection
**Document ID**: `${userId}_${moduleId}` (composite key)

```json
{
  "userId": "string (references users.uid)",
  "moduleId": "string (references modules.id)",
  "status": "string (In Progress|Completed)",
  "startedAt": "timestamp",
  "completedAt": "timestamp (optional)",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### 7. `user_materials` Collection
**Document ID**: `${userId}_${materialId}` (composite key)

```json
{
  "userId": "string (references users.uid)",
  "materialId": "string (references materials.id)",
  "isRead": "boolean",
  "readAt": "timestamp (optional)",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### 8. `user_rewards` Collection
**Document ID**: `${userId}_${rewardId}_${timestamp}` (composite key)

```json
{
  "userId": "string (references users.uid)",
  "rewardId": "number (references rewards.id)",
  "redeemedAt": "timestamp",
  "status": "string (Pending|Verified|Completed)",
  "verifiedAt": "timestamp (optional)",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### 9. `quiz_results` Collection
**Document ID**: Auto-generated numeric ID

```json
{
  "userId": "string (references users.uid)",
  "moduleId": "string (references modules.id)",
  "materialId": "string (references materials.id)",
  "selectedIndex": "number",
  "correctIndex": "number",
  "gain": "number",
  "createdAt": "timestamp"
}
```

---

## RELATIONSHIP DIAGRAM

### One-to-Many Relationships:
```
modules 1:N materials
  (modules.id) -> (materials.moduleId)

modules 1:N quiz_results
  (modules.id) -> (quiz_results.moduleId)

materials 1:N quiz_results
  (materials.id) -> (quiz_results.materialId)

rewards 1:N user_rewards
  (rewards.id) -> (user_rewards.rewardId)

leaderboard 1:N users
  (leaderboard.id) -> (users.uid)
```

### Many-to-Many Relationships (via Junction Tables):
```
users M:N user_modules M:N modules
  (users.uid) -> (user_modules.userId) -> (user_modules.moduleId) -> (modules.id)

users M:N user_materials M:N materials
  (users.uid) -> (user_materials.userId) -> (user_materials.materialId) -> (materials.id)

users M:N user_rewards M:N rewards
  (users.uid) -> (user_rewards.userId) -> (user_rewards.rewardId) -> (rewards.id)

users M:N quiz_results M:N modules M:N materials
  (users.uid) -> (quiz_results.userId)
  (quiz_results.moduleId) -> (modules.id)
  (quiz_results.materialId) -> (materials.id)
```

---

## DUMMY DATA WITH RELATIONS

### Users Data:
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
    }
  ]
}
```

### Modules Data:
```json
{
  "modules": [
    {
      "id": "module_0",
      "title": "Pengetahuan Dasar Lalu Lintas",
      "subtitle": "Konsep rambu, marka, dan perilaku aman",
      "order": 0,
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "id": "module_1",
      "title": "Rambu Lalu Lintas & Marka Jalan",
      "subtitle": "Rambu larangan, perintah, dan penunjuk",
      "order": 1,
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    }
  ]
}
```

### Materials Data:
```json
{
  "materials": [
    {
      "id": "mat_0_0",
      "moduleId": "module_0",
      "title": "Materi 1: Pengenalan Dasar",
      "content": "Lalu lintas adalah sistem pergerakan kendaraan...",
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
    }
  ]
}
```

### User Modules Junction Data:
```json
{
  "user_modules": [
    {
      "userId": "user_001",
      "moduleId": "module_0",
      "status": "In Progress",
      "startedAt": "2024-01-01T00:00:00Z",
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "userId": "user_001",
      "moduleId": "module_1",
      "status": "Completed",
      "startedAt": "2024-01-01T00:00:00Z",
      "completedAt": "2024-01-01T00:00:00Z",
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    }
  ]
}
```

### User Materials Junction Data:
```json
{
  "user_materials": [
    {
      "userId": "user_001",
      "materialId": "mat_0_0",
      "isRead": true,
      "readAt": "2024-01-01T00:00:00Z",
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    },
    {
      "userId": "user_001",
      "materialId": "mat_0_1",
      "isRead": false,
      "createdAt": "2024-01-01T00:00:00Z",
      "updatedAt": "2024-01-01T00:00:00Z"
    }
  ]
}
```

### Quiz Results Data:
```json
{
  "quiz_results": [
    {
      "id": 1,
      "userId": "user_001",
      "moduleId": "module_0",
      "materialId": "mat_0_0",
      "selectedIndex": 0,
      "correctIndex": 0,
      "gain": 30,
      "createdAt": "2024-01-01T00:00:00Z"
    },
    {
      "id": 2,
      "userId": "user_001",
      "moduleId": "module_0",
      "materialId": "mat_0_1",
      "selectedIndex": 2,
      "correctIndex": 0,
      "gain": 5,
      "createdAt": "2024-01-01T00:00:00Z"
    }
  ]
}
```

---

## FIRESTORE QUERY EXAMPLES

### Get User Progress:
```javascript
// Get all modules for a user with progress
const userModules = await db.collection('user_modules')
  .where('userId', '==', userId)
  .get();

// Get all materials for a user with read status
const userMaterials = await db.collection('user_materials')
  .where('userId', '==', userId)
  .get();
```

### Get Module with Materials:
```javascript
// Get module with its materials
const module = await db.collection('modules').doc(moduleId).get();
const materials = await db.collection('materials')
  .where('moduleId', '==', moduleId)
  .orderBy('order')
  .get();
```

### Get Quiz History:
```javascript
// Get quiz results for a user
const quizResults = await db.collection('quiz_results')
  .where('userId', '==', userId)
  .orderBy('createdAt', 'desc')
  .get();
```

---

## ADVANTAGES OF THIS STRUCTURE

### 1. **Proper Relations**
- One-to-Many relationships clearly defined
- Many-to-Many relationships via junction tables
- Referential integrity maintained

### 2. **Scalability**
- Easy to add new relationships
- Flexible for future requirements
- Efficient queries with proper indexing

### 3. **Data Integrity**
- Composite primary keys prevent duplicates
- Foreign key constraints ensure consistency
- Proper normalization

### 4. **Performance**
- Optimized for Firestore queries
- Efficient data retrieval patterns
- Minimal data duplication

---

## NEXT STEPS

1. **Update Firebase Import File** with proper relations
2. **Modify AppController** to handle junction tables
3. **Update UI Components** to show proper progress tracking
4. **Implement Proper Indexing** for better query performance

This structure provides a solid foundation for the DILAJU application with proper relational database design optimized for Firestore.
