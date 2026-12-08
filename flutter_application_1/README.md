# NyatetYukzs — Flutter

Aplikasi pencatatan keuangan pribadi yang menggunakan Flutter sebagai frontend dan NestJS + Prisma + MySQL sebagai backend.

## Kebutuhan

- Flutter SDK sesuai batas Dart SDK pada `pubspec.yaml`
- Backend NyatetYukzs berjalan pada port `3000`
- MySQL yang sudah dimigrasikan menggunakan Prisma

## Menjalankan aplikasi

Dari folder `flutter_application_1`:

```bash
flutter pub get
flutter run -d chrome
```

Secara default aplikasi menggunakan API `http://localhost:3000`.

### Mengubah alamat API

Alamat API dapat diatur saat menjalankan Flutter melalui `--dart-define`:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000
```

Untuk Android Emulator, gunakan alamat host emulator:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

Untuk perangkat fisik, gunakan alamat IP komputer yang menjalankan backend dan pastikan keduanya berada pada jaringan yang dapat saling terhubung. Contoh:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000
```

Ganti alamat contoh tersebut dengan alamat IP komputer sendiri. Backend juga harus mengizinkan origin web melalui variabel `CORS_ORIGINS` jika frontend dijalankan dari domain selain localhost.

## Pemeriksaan

```bash
flutter analyze
```

## Fitur yang terhubung ke API

- Registrasi dan login menggunakan JWT
- Pengambilan profil pengguna dan pembaruan informasi akun
- CRUD kategori pemasukan dan pengeluaran
- CRUD transaksi, termasuk catatan (note)
- Riwayat, pencarian, filter, dan ringkasan transaksi dari data API
