# Passly - Aplikasi Ticketing

Flutter + API PHP + MariaDB.

```
Flutter  ->  PHP API (folder api/)  ->  MariaDB (passly_db)
```

## Yang perlu di-install
- Flutter (stable terbaru)
- XAMPP (sudah termasuk PHP dan MariaDB)

## Setup database (sekali saja)
1. Buka XAMPP, Start **MySQL**.
2. Buka phpMyAdmin (`http://localhost/phpmyadmin`, atau `:8080` kalau Apache beda port).
3. Klik **Baru**, buat database `passly_db`, collation `utf8mb4_general_ci`.
4. Pilih `passly_db`, tab **Impor**, import berurutan:
   1. `database/passly_db.sql`
   2. `database/update_mariadb.sql`

## Menjalankan
Buka 2 terminal di folder project.

Terminal 1 (API):
```bash
php -S 0.0.0.0:8000 -t api
```
Kalau `php` tidak dikenali: `C:\xampp\php\php.exe -S 0.0.0.0:8000 -t api`

Cek di browser: http://localhost:8000/ping.php
Harus muncul `"success":true`.

Terminal 2 (Flutter):
```bash
flutter pub get
flutter run -d windows
```

## Akun uji
| Role  | Username | Password |
|-------|----------|----------|
| User  | nasya    | No3      |
| Admin | annisa   | admin110 |

## Troubleshooting
| Error | Solusi |
|-------|--------|
| Tidak bisa konek ke API | Server PHP belum jalan |
| Koneksi database gagal | MySQL di XAMPP belum Start |
| Unknown column 'poster_path' | `update_mariadb.sql` belum di-import |
| Android emulator tidak konek | Otomatis pakai `10.0.2.2:8000`. HP asli: ubah `_overrideBaseUrl` di `lib/services/api_service.dart` |