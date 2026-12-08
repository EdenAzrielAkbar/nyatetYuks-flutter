# NyatetYukzs

NyatetYukzs adalah aplikasi pencatatan keuangan pribadi dengan arsitektur:

- **Frontend:** Flutter
- **Backend:** NestJS
- **ORM:** Prisma 7
- **Database:** MySQL 8
- **Autentikasi:** JWT dengan password hash bcrypt

## Struktur repository

- `flutter_application_1/` — aplikasi Flutter
- `backend/` — REST API NestJS, Prisma schema, dan migrasi database

## Menyiapkan backend

```bash
cd backend
cp .env.example .env
```

Sesuaikan nilai di `.env`, khususnya `JWT_SECRET`. Untuk database development lokal, jalankan:

```bash
docker compose up -d mysql
npm ci
npm run prisma:generate
npm run prisma:migrate
npm run start:dev
```

Backend tersedia pada `http://localhost:3000`.

Perintah Prisma di atas menggunakan `prisma7.config.ts` secara eksplisit agar konfigurasi Prisma 7 yang berada pada nama file tersebut selalu ditemukan oleh CLI.

## Menyiapkan Flutter

Buka terminal baru:

```bash
cd flutter_application_1
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000
```

Untuk Android Emulator, ganti alamat API menjadi `http://10.0.2.2:3000`. Untuk perangkat fisik, gunakan IP komputer yang menjalankan backend.

## Pengujian dan pemeriksaan

Backend:

```bash
cd backend
npm run build
npm test
npm run lint
```

Flutter:

```bash
cd flutter_application_1
flutter analyze
```

## Keamanan konfigurasi

Jangan commit file `.env`, password database asli, atau JWT secret. Gunakan `.env.example` sebagai template konfigurasi. Kredensial default pada Docker Compose hanya ditujukan untuk development lokal dan wajib diganti sebelum deployment.
