# MyJodoh - Cross-Platform Matchmaking & Social App

**MyJodoh** adalah aplikasi pencarian pasangan (*matchmaking*) dan interaksi sosial lintas platform yang dibangun menggunakan **Flutter**, **Node.js (Express)**, dan **MySQL**. Aplikasi ini dirancang untuk memfasilitasi pengguna dalam menemukan pasangan maupun teman baru secara aman, terstruktur, dan interaktif.

---

## Demo Video
Tonton demonstrasi lengkap fitur aplikasi MyJodoh melalui tautan YouTube berikut:
- [Demo Aplikasi MyJodoh (YouTube)](https://youtu.be/MASUKKAN_LINK_VIDEO_KAMU)

---

## Fitur Utama

1. **Onboarding & Autentikasi Aman**
   - Animasi *splash screen* kustom menggunakan `CustomPaint`.
   - Mode tamu (*guest mode*) untuk meninjau fitur *discovery* sebelum mendaftar.
   - Autentikasi berbasis **JSON Web Token (JWT)** dengan penyimpanan sesi lokal melalui `SharedPreferences`.
   - Validasi wajib persetujuan Syarat, Ketentuan, dan Kebijakan Privasi saat pendaftaran akun.

2. **Discovery & Filter Lawan Jenis Otomatis**
   - Penyaringan kandidat otomatis berdasarkan lawan jenis (pria melihat kandidat wanita dan sebaliknya) serta mengecualikan profil yang telah dievaluasi.
   - Kartu kandidat multi-foto (hingga 3 foto galeri) dengan indikator bilah atas.
   - Interaksi gestur *swipe* kanan (**Suka**) dan kiri (**Lewati**), notifikasi ***It's a Match!*** saat saling menyukai, serta opsi muat ulang profil ketika daftar kandidat habis.

3. **Real-Time Chat & Komunitas**
   - Ruang percakapan personal dan grup komunitas dengan pembaruan pesan berkala (*polling* setiap 2 detik).
   - Pencarian dan penambahan teman secara langsung melalui `@username` atau nama lengkap.
   - Pembuatan grup komunitas baru (peran **Admin**) serta bergabung ke komunitas yang disarankan.
   - Penghapusan satu pesan secara permanen (*long press* / klik kanan) dan penghapusan riwayat obrolan beserta status *match*.

4. **Manajemen Profil & Galeri FIFO (3 Slot)**
   - Pembaruan foto profil utama (otomatis menghapus berkas foto lama di server) serta informasi biodata, domisili, pekerjaan/pendidikan, tujuan mencari pasangan, dan 12 kategori minat.
   - Manajemen galeri maksimal 3 foto dengan algoritma antrean **First-In, First-Out (FIFO)** yang otomatis menghapus foto paling lama dari server saat pengguna mengunggah foto keempat.

---

## Arsitektur & Teknologi

| Komponen | Teknologi |
| :--- | :--- |
| **Frontend (Mobile & Web)** | Flutter (Dart), `http`, `image_picker`, `shared_preferences` |
| **Backend (REST API)** | Node.js, Express.js, JWT (`jsonwebtoken`), `bcryptjs`, `multer` |
| **Database** | MySQL |

---

## Panduan Instalasi & Menjalankan Proyek

### 1. Prasyarat
- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Node.js](https://nodejs.org/) (v16 atau lebih baru)
- MySQL Server (XAMPP / Laragon / MySQL Standalone)

### 2. Setup Database
1. Buat database baru di MySQL dengan nama `myjodoh_db` (atau sesuaikan dengan konfigurasi `.env`).
2. Impor skema tabel yang tersedia di folder `backend/database/` (atau jalankan skrip SQL inisialisasi).

### 3. Setup Backend (Node.js)
```bash
cd backend
npm install
