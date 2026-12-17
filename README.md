# CampuShift

**Aplikasi mobile pengalihan barang bekas antar mahasiswa yang aman dan tepercaya.**

Tugas Besar Mata Kuliah Mobile Programming 2026 — Kelompok 3. Mendukung SDG 12 (Konsumsi dan Produksi yang Bertanggung Jawab).

## Tentang Aplikasi

Mahasiswa sering melepas atau mencari barang bekas perlengkapan kuliah lewat grup chat, tanpa kepastian kondisi barang, tempat bertemu, maupun bukti serah terima. CampuShift menyatukan proses tersebut dalam satu alur:

```
Listing berfoto riil  →  Kesepakatan (Jual / Barter / Hibah)  →  Pertemuan di titik temu resmi  →  Serah terima QR  →  Ulasan
```

Barang dapat berpindah tangan melalui tiga jalur:

| Jalur | Cara Kerja | Pembayaran |
|---|---|---|
| **Jual** | Peminat mengajukan pertemuan COD, pemilik mengonfirmasi. | Tunai, langsung saat bertemu |
| **Barter** | Tukar barang dengan barang, bisa disertai selisih tunai (*cash top-up*); kedua pihak wajib menyetujui (*dual-confirmation*). | Selisih tunai (jika ada) diserahkan saat bertemu |
| **Hibah** | Pemohon mengajukan klaim berdasarkan urgensi kebutuhan; donatur memilih penerima. | Gratis |

Hanya ada satu jenis akun (Mahasiswa). Dalam setiap transaksi, pengguna berperan sebagai **Pemilik Barang** (penjual/donatur) atau **Peminat** (pembeli/pengaju barter/pemohon).

Spesifikasi lengkap ada di [PRD](docs/prd/prd.md) ([versi PDF v1.4](docs/prd/PRD_CampusShift_Kelompok_3_v1.4.pdf)).

## Download & Panduan Instalasi (Android)

Aplikasi **CampuShift** untuk perangkat Android (Android 8.0 / API 26 ke atas) dapat diunduh langsung melalui **GitHub Releases** tanpa memerlukan Google Play Store:

- **Halaman Rilis Terbaru:** [Download CampuShift APK (Latest Release)](https://github.com/muhammadhabib16/CampusShift/releases/latest)
- **Daftar Semua Versi:** [Semua Rilis CampuShift](https://github.com/muhammadhabib16/CampusShift/releases)

### Memilih File APK
Pada halaman rilis terbaru, pilih salah satu file berikut di bagian **Assets**:
- **`CampuShift-vX.Y.Z-arm64-v8a.apk`** *(Direkomendasikan)* — ukuran lebih ringan, cocok untuk mayoritas HP Android modern (64-bit).
- **`CampuShift-vX.Y.Z-universal.apk`** — kompatibel untuk seluruh tipe perangkat Android (jika file `arm64-v8a` tidak cocok).

### Langkah Instalasi di HP Android
1. Buka link [Rilis Terbaru CampuShift](https://github.com/muhammadhabib16/CampusShift/releases/latest) melalui browser di HP Android Anda.
2. Ketuk file APK yang diinginkan pada bagian **Assets** untuk mengunduh.
3. Setelah selesai diunduh, buka file `.apk` tersebut melalui notifikasi unduhan atau aplikasi **File Manager**.
4. Jika muncul permintaan izin *"Instal aplikasi yang tidak dikenal"* (*Install from Unknown Sources*), ketuk **Setelan** lalu aktifkan izin untuk browser / File Manager Anda.
5. Ketuk **Instal** (*Install*). Jika muncul peringatan **Google Play Protect** (normal untuk aplikasi di luar Play Store), pilih **Detail lainnya → Tetap instal** (*Install anyway*).
6. Setelah selesai, buka aplikasi **CampuShift** dan daftar/masuk menggunakan akun mahasiswa (`@student.unand.ac.id`).

> Aplikasi secara default sudah terhubung ke server produksi (`https://campusshift-api.habibdev.site/api`), sehingga dapat langsung digunakan tanpa konfigurasi tambahan.

## Tim & Pembagian Modul

| Modul | Penanggung Jawab | NIM | Fokus |
|---|---|---|---|
| Pendukung: Autentikasi & Profil | Semua anggota | — | Register, login/logout JWT, edit profil |
| M1: Listing & Kondisi Fisik | Naufal Baihaqi Zachwan | 2411522025 | CRUD listing (Jual/Hibah), foto kamera, pencarian & filter |
| M2: Safe-Meet Point & Pertemuan | Bayu Mutawakkil | 2411522023 | Titik temu resmi + jarak GPS, jadwal pertemuan, rute Google Maps |
| M3: Barter & Cash Top-Up | Muhammad Habib | 2411522024 | Tawaran barter, negosiasi top-up, dual-confirmation, asset locking |
| M4: Serah Terima QR & Reputasi | Fadel Muhammad | 2411522029 | QR token sekali pakai, pemindai QR, bukti serah terima, ulasan |
| M5: Hibah & Klaim | Muhammad Racha Ardiwinata | 2411522020 | Klaim berbasis urgensi, antrean donatur, persetujuan klaim |

Backend REST API dikoordinasikan oleh Bayu dan Habib. Jadwal dan to-do tiap anggota ada di [timeline v4](docs/perencanaan/CampuShift_Timeline_v4.xlsx).

## Tech Stack

- **Mobile:** Flutter (Dart SDK `^3.13.1`), Material Design 3, target Android 8.0 (API 26) – Android 14
- **Arsitektur:** MVVM (`views/`, `viewmodels/`, `models/`, `services/`) dengan state management `provider` (`ChangeNotifier`)
- **Backend:** RESTful API mandiri (Node.js/Express) + basis data relasional, autentikasi JWT
- **Notifikasi:** Firebase Cloud Messaging (`firebase_messaging`) + `flutter_local_notifications` dengan channel modular per modul (M1–M5) dan suara notifikasi custom (`campusshift_notif.wav`), mendukung notifikasi *foreground*, *background*, hingga aplikasi ditutup (*terminated*)
- **Hardware:** Kamera (`image_picker`, `mobile_scanner`) dan GPS (`geolocator`)
- **Peta:** `flutter_map` dengan tile OpenStreetMap, hanya sebagai tampilan visual titik temu COD di sekitar Universitas Andalas
- **Firebase terbatas pada FCM:** database, autentikasi (JWT), dan penyimpanan file tetap menggunakan backend REST API mandiri
- **Tanpa payment gateway**

## Cakupan

**Termasuk:** autentikasi & profil, listing berfoto kamera, titik temu COD resmi di sekitar Universitas Andalas (peta visual dan jarak GPS), barter dengan dual-confirmation, klaim hibah, validasi serah terima dengan kode QR, ulasan & reputasi, serta push notification real-time (FCM) dan notifikasi lokal per modul.

**Tidak termasuk:**
- **Payment gateway dan pencatatan pembayaran.** Uang tunai (harga jual atau cash top-up) diserahkan langsung saat bertemu di titik temu; transaksi dinyatakan selesai melalui pemindaian QR serah terima, bukan konfirmasi pembayaran.
- Fitur chat antar pengguna dan pesan teks pada tawaran barter (komunikasi lanjutan direncanakan lewat WhatsApp), serta layanan kurir/ekspedisi.
- Platform iOS dan Web.

Daftar lengkap ada di PRD bagian 3 (Scope).

## Struktur Proyek

```
lib/
├── main.dart              # Entry point, inisialisasi FCM/notifikasi, tema, & MultiProvider
├── core/                  # Konstanta global (app_strings, app_tabs, listing_options)
├── theme/                 # Design system (app_tokens, app_theme, status_style)
├── shared/widgets/        # Komponen UI reusable (AppCard, StatusBadge, AppSnackBar, dll.)
├── models/                # Entitas data + fromJson/toJson seluruh modul
├── services/              # REST API, FCM (push_service), notifikasi lokal, & local storage
├── viewmodels/            # State & logika per modul (ChangeNotifier)
├── utils/                 # Fungsi bantu umum (formatters, haversine, error_message)
└── views/                 # UI (widget) per layar dan per modul
    ├── splash_screen.dart, onboarding_screen.dart
    ├── login_screen.dart, register_screen.dart
    ├── main_screen.dart, home_screen.dart, profile_screen.dart, notifications_screen.dart
    ├── home/              # Komponen Beranda (header, quick actions, active meetup, banner)
    ├── listing/           # Modul 1: Listing & Kondisi Fisik
    ├── safe_meet/         # Modul 2: Safe-Meet Point & Pertemuan
    ├── barter/            # Modul 3: Barter & Cash Top-Up
    ├── handover/          # Modul 4: Serah Terima QR & Reputasi
    └── hibah/             # Modul 5: Hibah & Klaim
test/                      # Unit test, widget test, & contract parsing test (64 tests)
docs/
├── README.md              # Indeks dokumen
├── prd/                   # PRD (md + PDF v1.4) dan diagram alur
├── teknis/                # Kontrak API & spesifikasi komponen UI
├── laporan/               # Deskripsi aplikasi, Progress Report, & refleksi anggota
├── perencanaan/           # Timeline & to-do per anggota
├── panduan/               # Instruksi demo per modul, TEAM_GUIDELINES, & aturan dosen
└── ai_logs/               # AI Usage Log per anggota
```

Alur data mengikuti MVVM: **View → ViewModel → Service → API/data**. View tidak memanggil service secara langsung. Jalankan `flutter test` untuk menjalankan seluruh pengujian.

## Menjalankan Aplikasi

**Prasyarat:** Flutter SDK (stable) dan emulator atau perangkat Android 8.0+.

```bash
git clone https://github.com/muhammadhabib16/CampusShift.git
cd CampusShift
flutter pub get
flutter run
```

**Backend & FCM:**
- Secara default aplikasi terhubung ke server produksi di [`lib/services/api_config.dart`](lib/services/api_config.dart) (`https://campusshift-api.habibdev.site/api`). Untuk pengembangan lokal, Anda dapat menimpanya saat menjalankan aplikasi dengan `--dart-define=API_BASE_URL=http://10.0.2.2:5000/api`.
- Untuk mengaktifkan push notification **FCM** pada build lokal Android, letakkan file `google-services.json` di `android/app/google-services.json` (file ini masuk `.gitignore`). Pada rilis otomatis GitHub Actions, file disuntikkan melalui secret `GOOGLE_SERVICES_JSON_BASE64`.

### Rilis Versi Baru (Otomatis via GitHub Actions)

Pipeline [`.github/workflows/release.yml`](.github/workflows/release.yml) akan otomatis menjalankan `flutter test`, membangun APK (`arm64-v8a` & `universal`), dan mempublikasikannya ke **GitHub Releases** setiap kali ada tag versi `v*`:

```bash
# 1. Naikkan versi di pubspec.yaml (mis. 1.0.1+2), lalu commit & push
# 2. Buat dan push tag versi baru
git tag v1.0.1
git push origin main v1.0.1
```

Atau jalankan secara manual lewat tab **Actions → Build & Release Android APK → Run workflow**.

## Alur Kerja Git

Ringkasan dari [TEAM_GUIDELINES.md](docs/panduan/TEAM_GUIDELINES.md):

1. Kerjakan di branch modul masing-masing: `modul-[nama]` (contoh: `modul-habib`). **Jangan commit atau push langsung ke `main`.**
2. Sebelum membuat Pull Request, sinkronkan dulu: `git pull origin main`.
3. Pastikan `flutter analyze` tidak menampilkan error.
4. Buat Pull Request ke `main`. Kabari grup jika mengubah file inti seperti `lib/main.dart` atau `pubspec.yaml`.
5. Catat setiap penggunaan AI di `docs/ai_logs/[nama]_logs.md` sesuai [template](docs/ai_logs/TEMPLATE.md).

## Dokumentasi

- [PRD](docs/prd/prd.md) ([PDF v1.4](docs/prd/PRD_CampusShift_Kelompok_3_v1.4.pdf)) — masalah, peran pengguna, requirement beserta aturan bisnis & kriteria penerimaan, siklus status, notifikasi, skenario uji
- [Kontrak API](docs/teknis/api_contract.md) & [Komponen UI](docs/teknis/components.md) — spesifikasi teknis integrasi backend dan design system
- [Deskripsi Aplikasi](docs/laporan/DESKRIPSI_APLIKASI.md) ([Word](docs/laporan/Deskripsi_Aplikasi_CampuShift_Kelompok_3.docx)) & [Laporan Refleksi](docs/laporan/refleksi/)
- [Timeline v4](docs/perencanaan/CampuShift_Timeline_v4.xlsx) — Gantt chart, to-do per anggota, milestone
- [Instruksi Demo Per Modul](docs/panduan/Instruksi_Demo_CampuShift_Per_Modul.docx) — skenario demo lengkap dengan timestamp per fitur
- [Panduan Tim](docs/panduan/TEAM_GUIDELINES.md) — Git, MVVM, integrasi antar modul, standar API & UI
- [Progress Report 1](docs/laporan/progress_report_1.md) ([PDF](docs/laporan/Progress_Report_1_CampuShift_Kelompok_3.pdf)) — progress aplikasi, kendala, code audit & refactoring, koordinasi tim
- [Aturan Project Mobile 2026](docs/panduan/Aturan_Project_Mobile_2026.md) — ketentuan tugas dari dosen
