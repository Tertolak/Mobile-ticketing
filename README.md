# Passly - Aplikasi Ticketing

Flutter + API PHP + MariaDB/MySQL.

```
Flutter  ->  PHP API (api/api.php)  ->  database passly_db
```

Yang disimpan ke database: **akun (login dan daftar)** dan **pesanan tiket**.

## Yang perlu di-install
- Flutter (stable terbaru)
- XAMPP atau Laragon (sudah termasuk PHP dan MariaDB/MySQL)

## Setup database (sekali saja)
1. Start **MySQL** (lewat XAMPP atau Laragon, pilih salah satu saja).
2. Buka phpMyAdmin.
3. Klik **Baru**, buat database `passly_db`, collation `utf8mb4_general_ci`.
4. Pilih `passly_db`, tab **Impor**, import berurutan:
   1. `database/passly_db.sql`
   2. `database/update_mariadb.sql`

Kalau pakai terminal:
```bash
mysql -u root -e "CREATE DATABASE passly_db CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci"
mysql -u root passly_db < database/passly_db.sql
mysql -u root passly_db < database/update_mariadb.sql
```

## Menjalankan
Buka 2 terminal di folder project.

Terminal 1 (API):
```bash
php -S 0.0.0.0:8090 -t api
```
Kalau `php` tidak dikenali: `C:\xampp\php\php.exe -S 0.0.0.0:8090 -t api`

Cek di browser: http://localhost:8090/ping.php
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

Akun baru bisa dibuat lewat tombol **Daftar** di halaman login.

## Troubleshooting
| Error | Solusi |
|-------|--------|
| Tidak bisa konek ke API / login lambat lalu pakai akun lokal | Server PHP (terminal 1) belum jalan |
| Koneksi database gagal | MySQL belum Start, atau database `passly_db` belum dibuat |
| Unknown column 'email' / 'poster_path' | `update_mariadb.sql` belum di-import |
| Port 8090 dipakai program lain | Jalankan di port lain, lalu ubah angka 8090 di `lib/services/api_service.dart` |
| MySQL tidak mau Start (port 3306 dipakai) | XAMPP dan Laragon tidak bisa jalan bersamaan. Pakai salah satu |
| Android emulator tidak konek | Otomatis memakai `10.0.2.2:8090`. HP asli: ubah alamat di `api_service.dart` ke IP komputer |
