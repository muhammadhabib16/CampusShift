# CampuShift — Deskripsi Aplikasi & Dokumentasi Proyek

![Logo CampuShift](../assets/images/app_logo.png)

> **CampuShift** — *Aplikasi Mobile Ekonomi Sirkular dan Pengalihan Barang Bekas Antar Mahasiswa yang Aman dan Tepercaya.*  
> Tugas Besar Mata Kuliah **Mobile Programming** — **Kelompok 3** (Universitas Andalas, 2026)  
> Mendukung **SDG 12** (*Responsible Consumption and Production* / Konsumsi dan Produksi yang Bertanggung Jawab).

---

## Daftar Isi

1. [Deskripsi Aplikasi](#1-deskripsi-aplikasi)
   - [1.1 Permasalahan yang Diselesaikan](#11-permasalahan-yang-diselesaikan)
   - [1.2 Deskripsi & Konsep Aplikasi](#12-deskripsi--konsep-aplikasi)
   - [1.3 Target Pengguna & Peran](#13-target-pengguna--peran)
   - [1.4 Alur Kerja Utama](#14-alur-kerja-utama)
2. [Daftar Fitur Aplikasi](#2-daftar-fitur-aplikasi)
   - [Modul Pendukung: Autentikasi & Manajemen Profil](#modul-pendukung-autentikasi--manajemen-profil)
   - [Modul 1: Listing Barang & Kondisi Fisik](#modul-1-listing-barang--kondisi-fisik)
   - [Modul 2: Safe-Meet Point & Jadwal Pertemuan](#modul-2-safe-meet-point--jadwal-pertemuan)
   - [Modul 3: Sistem Barter & Cash Top-Up](#modul-3-sistem-barter--cash-top-up)
   - [Modul 4: Validasi Serah Terima QR & Reputasi](#modul-4-validasi-serah-terima-qr--reputasi)
   - [Modul 5: Hibah Sosial Kampus & Klaim Berbasis Kebutuhan](#modul-5-hibah-sosial-kampus--klaim-berbasis-kebutuhan)
   - [Fitur Pendukung Sistem](#fitur-pendukung-sistem)
3. [Screenshot & Diagram Terkait](#3-screenshot--diagram-terkait)
   - [3.1 Diagram Alur Aplikasi](#31-diagram-alur-aplikasi)
   - [3.2 Galeri Screenshot Antarmuka Aplikasi](#32-galeri-screenshot-antarmuka-aplikasi)
4. [Tech Stack yang Digunakan](#4-tech-stack-yang-digunakan)
   - [4.1 Mobile Frontend (Android)](#41-mobile-frontend-android)
   - [4.2 Backend & Database](#42-backend--database)
   - [4.3 Infrastruktur, DevOps & Pengujian](#43-infrastruktur-devops--pengujian)
   - [4.4 Arsitektur Sistem](#44-arsitektur-sistem)
5. [Pembagian Tanggung Jawab Anggota Kelompok](#5-pembagian-tanggung-jawab-anggota-kelompok)
   - [5.1 Matriks Tanggung Jawab per Modul](#51-matriks-tanggung-jawab-per-modul)
   - [5.2 Rincian Tugas & Komponen per Anggota](#52-rincian-tugas--komponen-per-anggota)
   - [5.3 Koordinasi Backend & Alur Kerja Tim](#53-koordinasi-backend--alur-kerja-tim)

---

## 1. Deskripsi Aplikasi

### 1.1 Permasalahan yang Diselesaikan

Mahasiswa yang ingin melepas atau memperoleh barang bekas perlengkapan kuliah (buku referensi, kalkulator saintifik, meja lipat, perabot kos, hingga perangkat elektronik) di lingkungan kampus umumnya bergantung pada **grup chat informal** (WhatsApp/Telegram) atau media sosial. Cara ini menimbulkan sejumlah permasalahan utama:

1. **Ketidakpastian Kondisi Fisik Barang (*Catfishing*):** Tidak ada mekanisme yang menjamin foto yang diunggah merupakan kondisi riil barang saat ini, termasuk detail cacat atau minus pemakaian.
2. **Risiko Keamanan Pertemuan Tatap Muka (COD):** Lokasi pertemuan ditentukan secara informal tanpa panduan keamanan, sehingga mahasiswa—terutama mahasiswa baru—sering merasa khawatir saat bertransaksi tatap muka.
3. **Keterbatasan Opsi Transaksi Non-Tunai:** Mahasiswa dengan dana terbatas kesulitan memperoleh perlengkapan kuliah karena saluran biasa hanya berfokus pada jual beli tunai, tanpa mekanisme tukar barang (*barter*) yang adil atau penyaluran donasi (*hibah*) yang tepat sasaran.
4. **Tidak Adanya Bukti Serah Terima yang Sah:** Saat barang berpindah tangan, tidak ada validasi digital maupun bukti permanen yang menyatakan transaksi telah selesai secara sah.
5. **Minimnya Rekam Jejak & Kepercayaan Antar Pengguna:** Sulit mengetahui reputasi mitra transaksi sebelum bertemu, sehingga meningkatkan keraguan untuk bertransaksi dan berujung pada banyaknya barang layak pakai yang terbuang percuma.

> **Masalah Utama yang Diprioritaskan:** *Kurangnya kepercayaan (trust) dalam proses pengalihan barang bekas antar mahasiswa—mulai dari kejelasan kondisi barang, keamanan lokasi pertemuan, hingga kepastian bukti serah terima.*

---

### 1.2 Deskripsi & Konsep Aplikasi

**CampuShift** adalah platform mobile Android berbasis ekonomi sirkular yang dirancang khusus untuk civitas akademika **Universitas Andalas (Unand), Padang** sebagai kampus pilot. Aplikasi ini menyatukan seluruh proses pengalihan barang bekas layak pakai dalam satu alur yang aman, transparan, dan terverifikasi kampus (`@student.unand.ac.id`).

CampuShift memfasilitasi **tiga jalur pengalihan barang** dalam satu ekosistem terpadu:

| Jalur Transaksi | Mekanisme Kerja | Penyelesaian Pembayaran |
|---|---|---|
| **Jual (COD Tunai)** | Peminat mengajukan jadwal pertemuan di *Safe-Meet Point*, pemilik mengonfirmasi, barang terkunci (*Reserved*), lalu serah terima di lokasi. | Tunai langsung saat bertemu (tanpa *payment gateway*). |
| **Barter (Tukar Barang)** | Pengaju menawar barang dengan barang miliknya yang berstatus *Available*, dapat disertai selisih tunai (*cash top-up*). Wajib disetujui kedua pihak (*Dual-Confirmation*) agar kedua aset terkunci. | Selisih tunai (jika ada) diserahkan langsung saat bertemu. |
| **Hibah (Donasi Gratis)** | Pemohon mengajukan klaim terstruktur dengan memilih tingkat urgensi dan menuliskan justifikasi kebutuhan (min. 100 karakter). Donatur memilih penerima dari antrean prioritas. | Gratis (Rp0). |

---

### 1.3 Target Pengguna & Peran

Aplikasi hanya memiliki **satu jenis akun**, yaitu **Mahasiswa** (terverifikasi NIM & email `@student.unand.ac.id`). Segmen pengguna utamanya meliputi:
- **Mahasiswa Tingkat Akhir:** Ingin melepas barang kuliah dan perabot kos sebelum lulus (jual, barter, atau hibah).
- **Mahasiswa Baru:** Membutuhkan perlengkapan kuliah terjangkau dengan jaminan kondisi riil dan lokasi COD aman.
- **Mahasiswa Berdana Terbatas:** Membutuhkan akses perlengkapan belajar tanpa atau dengan sedikit uang tunai melalui jalur Barter dan Hibah.

Peran pengguna ditentukan **per transaksi**:
- **Pemilik Barang** (*Penjual* pada jalur Jual / *Donatur* pada jalur Hibah / *Penerima* pada jalur Barter): mengelola listing, menanggapi permintaan, menampilkan QR serah terima, dan memberi ulasan.
- **Peminat** (*Pembeli* pada jalur Jual / *Pengaju* pada jalur Barter / *Pemohon* pada jalur Hibah): mencari barang, mengajukan transaksi/pertemuan, memindai QR serah terima, dan memberi ulasan.

---

### 1.4 Alur Kerja Utama

Seluruh jalur transaksi bermuara pada alur inti yang konsisten:

```text
Registrasi & Login (@student.unand.ac.id)
   └──► Listing Barang Berfoto Kamera Riil (Jual / Hibah / Terbuka Barter)
           └──► Kesepakatan Transaksi (Ajukan COD / Barter Dual-Confirmation / Klaim Hibah)
                   └──► Pertemuan di Safe-Meet Point Resmi Kampus (GPS + Rute Google Maps)
                           └──► Validasi Serah Terima Kode QR Dinamis (Token 5 Menit)
                                   └──► Bukti Serah Terima Digital & Ulasan Reputasi Permanen
```

---

## 2. Daftar Fitur Aplikasi

### Modul Pendukung: Autentikasi & Manajemen Profil
*Infrastruktur bersama yang menjadi fondasi seluruh modul:*
- **Splash Screen & Onboarding:** Pengenalan singkat nilai dan alur aplikasi saat pertama kali dibuka.
- **Registrasi Akun Kampus:** Validasi NIM (10 digit unik), nama lengkap, email resmi mahasiswa (`@student.unand.ac.id`), dan kata sandi terenkripsi (*bcrypt hash*).
- **Login, Auto-Login & Logout:** Autentikasi berbasis **JSON Web Token (JWT)** dengan penyimpanan sesi lokal (`shared_preferences`), auto-login saat sesi masih valid, serta penanganan otomatis saat token kedaluwarsa.
- **Manajemen Profil Pribadi:** Melihat dan menyunting nama, nomor telepon, bio, serta foto profil (melalui kamera/galeri).
- **Profil Publik Mitra:** Menampilkan skor reputasi (rata-rata rating) dan riwayat ulasan pengguna lain yang diakses dari detail listing, barter, atau pertemuan.

---

### Modul 1: Listing Barang & Kondisi Fisik
*Menjamin transparansi kondisi barang dan kemudahan pencarian:*
- **CRUD Listing Barang:** Membuat, melihat, menyunting, mengarsipkan, mengaktifkan kembali, dan menghapus permanen listing bertipe **Jual** (dengan harga & opsi *Terbuka untuk Barter*) atau **Hibah** (otomatis Rp0).
- **Multi-Angle Visual QA (Kamera Wajib):** Mewajibkan pengambilan **2 hingga 3 foto riil** (tampak utama & detail kondisi/cacat) langsung dari kamera perangkat (`image_picker` mode kamera) dengan kompresi otomatis untuk mencegah manipulasi foto galeri.
- **Label Kondisi Fisik Terstandar:** Penandaan kondisi barang (*Baru*, *Sangat Baik*, *Baik*, *Cukup*) dan kategori akademik (*Buku & Referensi*, *Furnitur Kos*, *Elektronik*, *Alat Perkuliahan*).
- **Pencarian & Filter Katalog:** Pencarian kata kunci pada judul/deskripsi serta filter berdasarkan kategori akademik, tipe listing (*Jual*, *Hibah*, *Terbuka Barter*), dan rentang harga.
- **Halaman Barang Saya:** Manajemen status listing (*Available*, *Reserved*, *Completed*, *Archived*) beserta informasi asal kesepakatan.
- **Notifikasi *Listing Stale Alert*:** Notifikasi lokal terjadwal 14 hari setelah listing dibuat/diperbarui jika barang belum mengalami transaksi.

---

### Modul 2: Safe-Meet Point & Jadwal Pertemuan
*Menjamin keamanan lokasi COD dan ketepatan waktu pertemuan:*
- **Direktori & Peta Titik Temu Resmi:** Daftar dan peta visual interaktif (`flutter_map` + tile OpenStreetMap) yang menampilkan titik temu resmi di sekitar kampus Universitas Andalas (pos satpam, perpustakaan, gedung pusat, dll.) lengkap dengan jam operasional, patokan, dan fitur keamanan.
- **Perhitungan Jarak GPS Presisi:** Menggunakan sensor GPS (`geolocator`) dan **formula Haversine** untuk menghitung jarak ke tiap titik temu dalam meter/kilometer serta mengurutkan dari yang terdekat (dilengkapi *graceful fallback* jika izin lokasi ditolak/GPS mati).
- **Manajemen Jadwal Pertemuan (CRUD Meetups):** Mengajukan jadwal pertemuan (minimal 1 jam hingga maksimal 14 hari ke depan), mengubah jadwal selama berstatus *Diajukan*, mengonfirmasi/menolak (oleh Pemilik), membatalkan pertemuan *Dikonfirmasi*, serta menghapus permanen ajakan *Diajukan*.
- **Integrasi Navigasi Google Maps:** Tombol *"Buka Rute"* yang meluncurkan navigasi langsung ke koordinat titik temu via Google Maps Intent (atau browser sebagai cadangan).
- **Notifikasi *Meeting Reminder*:** Notifikasi lokal terjadwal **30 menit sebelum waktu pertemuan** yang telah dikonfirmasi.

---

### Modul 3: Sistem Barter & Cash Top-Up
*Memfasilitasi pertukaran barang non-tunai yang adil dan anti-klaim sepihak:*
- **Pengajuan Tawaran Barter:** Memilih barang milik sendiri yang berstatus *Available* untuk ditukar dengan barang target bertanda *Terbuka untuk Barter*, dilengkapi opsi selisih tunai (*Cash Top-Up*) beserta penentuan pihak pembayar.
- **Negosiasi & Manajemen Tawaran (CRUD Barter Deals):** Melihat daftar tawaran *Masuk* dan *Keluar*, mengajukan tawaran balik (*counter-offer*) nominal *cash top-up* (status *Negotiating*), menolak tawaran, membatalkan tawaran berjalan, serta menghapus permanen tawaran *Pending* yang belum ditanggapi.
- **Mekanisme *Dual-Confirmation*:** Kedua pihak wajib menekan tombol **"Setuju & Kunci Kesepakatan"** secara terpisah pada akun masing-masing. Jika terjadi perubahan nominal *top-up*, status konfirmasi kedua pihak otomatis direset.
- ***Asset Locking Engine* (Server-Side):** Saat kedua pihak mengonfirmasi, server secara atomik mengunci status tawaran menjadi *Locked*, mengubah kedua barang menjadi *Reserved*, dan otomatis menolak tawaran lain yang melibatkan barang tersebut.
- **Notifikasi *Barter Alert*:** Memberi tahu pengguna saat ada tawaran baru, tawaran balik, penguncian kesepakatan, atau pembatalan.

---

### Modul 4: Validasi Serah Terima QR & Reputasi
*Memberikan bukti digital yang sah saat serah terima dan membangun kepercayaan komunitas:*
- **Generator Token QR Dinamis (Pemilik Barang):** Menghasilkan token acak sekali pakai yang berlaku **5 menit** dalam bentuk kode QR (`qr_flutter`) lengkap dengan hitung mundur (*countdown*), pemeriksaan status berkala, serta fitur pembatalan sesi QR aktif (*Delete*).
- **Pemindai & Validasi QR Instan (Peminat):** Memindai kode QR menggunakan kamera (`mobile_scanner`). Server memvalidasi kepemilikan pertemuan, masa berlaku, dan status pemakaian token; jika valid, status pertemuan menjadi *Selesai* dan barang (termasuk kedua barang pada jalur Barter) berubah menjadi *Completed*.
- **Bukti Serah Terima Digital (*Digital Handover Receipt*):** Menerbitkan tanda terima digital permanen bernomor bukti unik yang mencatat detail barang, kedua pihak, titik temu, jalur transaksi, dan waktu validasi dalam riwayat transaksi.
- **Sistem Ulasan & Skor Reputasi:** Pemberian rating bintang (1–5) dan komentar ulasan setelah transaksi selesai. Ulasan bersifat **permanen** (tidak dapat dihapus demi integritas reputasi) dan hanya dapat disunting 1 kali dalam 7 hari (dengan label *"Diedit"*).
- **Notifikasi *Handover Success Alert* & *Review Reminder*:** Notifikasi langsung setelah QR tervalidasi dan pengingat pemberian ulasan.

---

### Modul 5: Hibah Sosial Kampus & Klaim Berbasis Kebutuhan
*Menyalurkan donasi perlengkapan belajar secara adil dan tepat sasaran:*
- **Katalog Hibah Sosial:** Menampilkan daftar barang donasi gratis (berasal dari listing bertipe *Hibah* pada Modul 1) yang tersedia di lingkungan kampus.
- **Formulir Klaim Terstruktur (*Need-Based Claim*):** Pemohon memilih tingkat urgensi (*Mendesak*, *Sedang*, *Rendah*) dan menuliskan justifikasi kebutuhan minimal **100 karakter** (maksimal 1.000 karakter) dengan penghitung karakter real-time. Dibatasi maksimal 1 klaim per barang dan 3 klaim aktif sekaligus per pemohon.
- **Manajemen Klaim Pemohon (CRUD Claims):** Melihat status klaim, menyunting urgensi/justifikasi selama masih *Pending*, membatalkan klaim *Approved* sebelum serah terima, dan menghapus permanen klaim *Pending*.
- **Antrean Klaim Prioritas (Donatur):** Menampilkan daftar pemohon yang diurutkan otomatis berdasarkan **tingkat urgensi** (*Mendesak → Sedang → Rendah*) kemudian **waktu pengajuan paling awal**, lengkap dengan profil dan skor reputasi pemohon.
- **Persetujuan & Penolakan Klaim:** Donatur dapat menyetujui satu pemohon (barang otomatis menjadi *Reserved* dan klaim lain otomatis ditolak) lalu pemohon diarahkan menjadwalkan pengambilan di *Safe-Meet Point* (Modul 2).
- **Notifikasi *Claim Status Alert* & *Pickup Reminder*:** Pemberitahuan saat klaim baru masuk, disetujui/ditolak, serta pengingat jadwal pengambilan.

---

### Fitur Pendukung Sistem
- **Deteksi Konektivitas & *Offline Banner*:** Memantau status koneksi internet (`connectivity_plus`) dan menampilkan banner informatif saat perangkat sedang *offline* tanpa membuat aplikasi *crash*.
- **Pusat Notifikasi (*Notification Center*):** Halaman khusus untuk melihat seluruh riwayat pemberitahuan transaksi dan status aktivitas pengguna.
- **Toleransi Kegagalan Hardware & Izin:** Penanganan dialog informatif jika izin Kamera, Lokasi/GPS, atau Notifikasi ditolak maupun dicabut saat aplikasi berjalan.

---

## 3. Screenshot & Diagram Terkait

### 3.1 Diagram Alur Aplikasi

Berikut adalah diagram alur sistem yang telah terdokumentasi di repositori:

| Diagram | Visual |
|---|---|
| **Alur Inti CampuShift** | ![Alur Inti CampuShift](prd/diagrams/alur-inti.svg) |
| **Flow 0 — Autentikasi & Profil** | ![Flow 0 Autentikasi](prd/diagrams/flow-0-autentikasi.svg) |
| **Flow 1 — Listing Barang** | ![Flow 1 Listing](prd/diagrams/flow-1-listing.svg) |
| **Flow 2 — Jalur Jual (COD)** | ![Flow 2 Jual](prd/diagrams/flow-2-jual.svg) |
| **Flow 3 — Jalur Barter** | ![Flow 3 Barter](prd/diagrams/flow-3-barter.svg) |
| **Flow 4 — Jalur Hibah** | ![Flow 4 Hibah](prd/diagrams/flow-4-hibah.svg) |
| **Flow 5 — Serah Terima QR & Ulasan** | ![Flow 5 Serah Terima](prd/diagrams/flow-5-serah-terima.svg) |

---

### 3.2 Galeri Screenshot Antarmuka Aplikasi

> **Catatan:** Letakkan file tangkapan layar aplikasi (`.png`) di folder `docs/screenshots/` sesuai nama file di bawah agar seluruh gambar tampil otomatis pada dokumen ini.

#### A. Autentikasi, Beranda & Profil (Modul Pendukung)
| Splash & Onboarding | Login & Registrasi | Beranda (Home) | Profil & Edit Profil |
| :---: | :---: | :---: | :---: |
| ![Splash & Onboarding](screenshots/01_splash_onboarding.png) | ![Login & Registrasi](screenshots/02_login_register.png) | ![Beranda](screenshots/03_home.png) | ![Profil](screenshots/04_profile.png) |
| *Tampilan pembuka & pengenalan alur CampuShift* | *Autentikasi akun `@student.unand.ac.id`* | *Ringkasan pertemuan aktif, kategori & listing terbaru* | *Data mahasiswa, reputasi & sunting profil* |

#### B. Listing Barang & Kondisi Fisik (Modul 1)
| Katalog & Filter Pencarian | Detail Barang | Form Tambah Listing (Kamera) | Barang Saya |
| :---: | :---: | :---: | :---: |
| ![Katalog](screenshots/05_catalog_filter.png) | ![Detail Barang](screenshots/06_item_detail.png) | ![Tambah Listing](screenshots/07_add_listing.png) | ![Barang Saya](screenshots/08_my_items.png) |
| *Pencarian kata kunci, filter kategori, tipe & harga* | *Galeri foto riil, label kondisi & tombol aksi* | *Pengambilan 2–3 foto langsung dari kamera* | *Manajemen status Available, Reserved & Archived* |

#### C. Safe-Meet Point & Jadwal Pertemuan (Modul 2)
| Direktori & Peta Safe-Meet | Detail Titik Temu & Rute | Form Ajukan Pertemuan | Pertemuan Saya & Detail |
| :---: | :---: | :---: | :---: |
| ![Peta Safe-Meet](screenshots/09_safe_meet_map.png) | ![Detail Safe-Meet](screenshots/10_safe_meet_detail.png) | ![Form Pertemuan](screenshots/11_meetup_form.png) | ![Pertemuan Saya](screenshots/12_my_meetups.png) |
| *Peta OpenStreetMap Unand & jarak GPS Haversine* | *Panduan keamanan & tombol rute Google Maps* | *Pemilihan lokasi resmi & jadwal pertemuan* | *Konfirmasi, tolak, batal & hapus jadwal* |

#### D. Sistem Barter & Cash Top-Up (Modul 3)
| Pilih Barang Barter | Form Negosiasi & Top-Up | Daftar Tawaran Barter | Konfirmasi & Asset Locking |
| :---: | :---: | :---: | :---: |
| ![Pilih Barang](screenshots/13_barter_select.png) | ![Negosiasi Barter](screenshots/14_barter_negotiation.png) | ![Daftar Barter](screenshots/15_barter_list.png) | ![Dual Confirmation](screenshots/16_barter_lock.png) |
| *Bottom sheet pemilihan barang milik sendiri* | *Input selisih tunai & pihak pembayar* | *Tab tawaran Masuk & Keluar* | *Dual-Confirmation & status Asset Terkunci* |

#### E. Serah Terima QR & Reputasi (Modul 4)
| Tampilkan QR Dinamis | Pemindai QR Kamera | Bukti Serah Terima Digital | Form Ulasan & Profil Publik |
| :---: | :---: | :---: | :---: |
| ![QR Penjual](screenshots/17_qr_display.png) | ![QR Scanner](screenshots/18_qr_scanner.png) | ![Digital Receipt](screenshots/19_handover_receipt.png) | ![Ulasan Reputasi](screenshots/20_review_reputation.png) |
| *Kode QR sekali pakai dengan hitung mundur 5 menit* | *Validasi instan via kamera `mobile_scanner`* | *Riwayat transaksi & nomor bukti permanen* | *Rating bintang 1–5, komentar & skor mitra* |

#### F. Hibah Sosial Kampus & Klaim (Modul 5)
| Katalog Hibah | Form Ajukan Klaim | Antrean Klaim (Donatur) | Status & Detail Klaim |
| :---: | :---: | :---: | :---: |
| ![Katalog Hibah](screenshots/21_grant_catalog.png) | ![Form Klaim](screenshots/22_claim_form.png) | ![Antrean Donatur](screenshots/23_donor_queue.png) | ![Detail Klaim](screenshots/24_claim_detail.png) |
| *Daftar barang donasi gratis tersedia* | *Pilihan urgensi & justifikasi min. 100 karakter* | *Urutan prioritas Mendesak → Sedang → Rendah* | *Persetujuan klaim & lanjut jadwal COD* |

---

## 4. Tech Stack yang Digunakan

### 4.1 Mobile Frontend (Android)

| Kategori | Teknologi / Library | Versi / Keterangan |
|---|---|---|
| **Framework & Bahasa** | Flutter SDK & Dart | Dart SDK `^3.13.1`, target Android 8.0 (API 26) – Android 14 |
| **Design System** | Material Design 3 | Tema kustom terpusat (`lib/theme/app_theme.dart`, warna utama `#0D9488`) |
| **Arsitektur & State Management** | MVVM + `provider` (`^6.1.5+1`) | Pemisahan `models/`, `services/`, `viewmodels/` (`ChangeNotifier`), dan `views/` |
| **Networking & Konektivitas** | `http` (`^1.6.0`), `connectivity_plus` (`^7.3.2`) | Komunikasi RESTful API (JSON & Multipart Upload) serta deteksi status jaringan |
| **Penyimpanan Lokal** | `shared_preferences` (`^2.5.5`), `path_provider` (`^2.1.6`) | Penyimpanan sesi JWT, preferensi lokal, dan direktori sementara |
| **Hardware — Kamera & QR** | `image_picker` (`^1.0.7`), `mobile_scanner` (`^6.0.11`), `qr_flutter` (`^4.1.0`) | Pengambilan foto riil langsung dari kamera, pemindaian QR, dan generasi QR dinamis |
| **Hardware — GPS & Peta** | `geolocator` (`^13.0.2`), `flutter_map` (`^7.0.2`), `latlong2` (`^0.9.1`), `url_launcher` (`^6.3.1`) | Deteksi lokasi GPS, peta OpenStreetMap titik temu Unand, perhitungan jarak Haversine, dan Google Maps Intent |
| **Notifikasi** | `flutter_local_notifications` (`^22.3.1`), `firebase_core` (`^5.1.0`), `firebase_messaging` (`^17.0.1`) | Notifikasi lokal terjadwal/langsung pada perangkat serta push notification (FCM) untuk event lintas pengguna |
| **Utilitas & Format** | `intl` (`^0.20.2`) | Format mata uang Rupiah dan penanggalan lokal Indonesia |

---

### 4.2 Backend & Database

| Kategori | Teknologi / Library | Versi / Keterangan |
|---|---|---|
| **Runtime & Framework** | Node.js + Express.js (`^5.2.1`) | RESTful API mandiri (`be-campusshift`) dengan struktur modular (`routes/`, `controllers/`, `middlewares/`, `utils/`) |
| **Database & ORM** | MySQL `8.0` + Prisma ORM (`^5.22.0`) | Basis data relasional (11 tabel: `USERS`, `ITEMS`, `ITEM_PHOTOS`, `SAFE_MEET_POINTS`, `MEETUPS`, `BARTER_DEALS`, `HANDOVER_TOKENS`, `HANDOVER_RECEIPTS`, `REVIEWS`, `CLAIMS`, `DEVICE_TOKENS`) |
| **Autentikasi & Keamanan** | `jsonwebtoken` (`^9.0.3`), `bcryptjs` (`^3.0.3`), `helmet` (`^8.3.0`), `cors` (`^2.8.6`), `express-rate-limit` (`^8.7.0`), `express-validator` (`^7.3.2`) | Autentikasi berbasis JWT, hashing password, proteksi header HTTP, pembatasan laju request, dan validasi input server-side |
| **Media Upload** | `multer` (`^2.4.0`) | Pengelolaan unggahan berkas foto barang dan foto profil ke penyimpanan persisten server (`public/uploads`) |
| **Push Notification Server** | `firebase-admin` (`^13.10.0`) | Pengiriman notifikasi push untuk event pertemuan, barter, dan klaim hibah |

---

### 4.3 Infrastruktur, DevOps & Pengujian

| Kategori | Teknologi / Layanan | Keterangan |
|---|---|---|
| **Containerization** | Docker & Docker Compose | Orkestrasi 3 container: `campusshift-db` (MySQL 8.0), `campusshift-api` (Node.js), dan `campusshift-nginx` |
| **Reverse Proxy & Hosting** | Nginx (`nginx:alpine`) pada VPS Mandiri | Routing API produksi di `https://campusshift-api.habibdev.site/api` |
| **CI/CD & Distribusi APK** | GitHub Actions (`.github/workflows/release.yml`) | Otomatisasi `flutter test`, build APK (`arm64-v8a` & `universal`), dan publikasi ke **GitHub Releases** pada setiap tag `v*` |
| **Pengujian & Kualitas Kode** | `flutter_test`, `flutter_lints` (`^6.0.0`), Node built-in test (`node --test`) | Unit test & widget test frontend, static analysis (`flutter analyze`), serta pengujian E2E backend (`tests/e2e.js`) |

---

### 4.4 Arsitektur Sistem

```text
┌─────────────────────────────────────────────────────────────────────────┐
│                     Android App (Flutter — MVVM)                        │
│  Views (UI) ──► ViewModels (Provider) ──► Services (HTTP / Hardware)    │
│                 • Kamera (image_picker, mobile_scanner)                 │
│                 • GPS & Peta (geolocator, flutter_map / OSM)            │
│                 • Notifikasi (flutter_local_notifications + FCM)          │
└───────────────────────────────────┬─────────────────────────────────────┘
                                    │ HTTPS REST API (JWT Bearer)
                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                   VPS Mandiri (Docker Compose)                          │
│  ┌──────────────┐    ┌─────────────────────────┐    ┌────────────────┐  │
│  │ Nginx Proxy  │───►│ Node.js + Express 5 API │───►│   MySQL 8.0    │  │
│  │ (alpine)     │    │  • Prisma ORM           │    │  (db-data vol) │  │
│  └──────────────┘    │  • Multer (/uploads)    │    └────────────────┘  │
│                      │  • JWT + Rate Limit     │                        │
│                      └─────────────────────────┘                        │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 5. Pembagian Tanggung Jawab Anggota Kelompok

Proyek **CampuShift** dikerjakan oleh **Kelompok 3** yang beranggotakan 5 mahasiswa. Pembagian kerja dirancang agar setiap anggota bertanggung jawab penuh atas **satu modul fungsional utama** (lengkap dengan operasi CRUD, integrasi hardware/API, dan notifikasi), sementara **Modul Pendukung (Autentikasi & Profil)** dikerjakan bersama sebagai fondasi.

### 5.1 Matriks Tanggung Jawab per Modul

| No. | Anggota Kelompok | NIM | Modul Tanggung Jawab | Branch Git | Fokus Utama |
| :-: |---|---|---|---|---|
| 1 | **Naufal Baihaqi Zachwan** | `2411522025` | **Modul 1:** Listing Barang & Kondisi Fisik | `modul-naufal` | CRUD listing (Jual/Hibah), wajib foto kamera (2–3 foto), pencarian & filter, manajemen status barang, *Listing Stale Alert*. |
| 2 | **Bayu Mutawakkil** | `2411522023` | **Modul 2:** Safe-Meet Point & Jadwal Pertemuan *(+ Koordinator Backend)* | `modul-bayu` | Direktori & peta titik temu resmi Unand (`flutter_map`), jarak GPS Haversine (`geolocator`), CRUD jadwal pertemuan, rute Google Maps, *Meeting Reminder*. |
| 3 | **Muhammad Habib** | `2411522024` | **Modul 3:** Barter & Cash Top-Up *(+ Koordinator Backend & Rilis)* | `modul-habib` | Pengajuan & negosiasi barter + *cash top-up*, mekanisme *Dual-Confirmation*, *Asset Locking*, *Barter Alert*, integrasi repositori & CI/CD rilis APK. |
| 4 | **Fadel Muhammad** | `2411522029` | **Modul 4:** Serah Terima QR & Reputasi | `modul-fadel` | Generator QR token dinamis 5 menit (`qr_flutter`), pemindai QR (`mobile_scanner`), bukti serah terima digital, ulasan permanen & profil reputasi, *Handover Success Alert*. |
| 5 | **Muhammad Racha Ardiwinata** | `2411522020` | **Modul 5:** Hibah & Klaim Berbasis Kebutuhan | `modul-racha` | Katalog hibah sosial, formulir klaim terstruktur (urgensi + justifikasi min. 100 karakter), antrean prioritas donatur, persetujuan/penolakan klaim, *Claim Status Alert*. |
| — | **Seluruh Anggota Tim** | — | **Modul Pendukung:** Autentikasi, Profil & Integrasi | `main` | Splash, Onboarding, Registrasi/Login JWT, Edit Profil, navigasi utama, standar UI/MVVM, serta dokumentasi & pengujian bersama. |

---

### 5.2 Rincian Tugas & Komponen per Anggota

1. **Naufal Baihaqi Zachwan (`2411522025`) — Modul 1: Listing & Kondisi Fisik**
   - **Models & Services:** `item_model.dart`, `listing_summary.dart`, `item_service.dart`.
   - **ViewModel:** `item_viewmodel.dart`.
   - **Views:** `catalog_screen.dart`, `item_detail_screen.dart`, `add_listing_screen.dart`, `edit_listing_screen.dart`, `my_items_screen.dart`.
   - **Tanggung Jawab Utama:** Integrasi kamera (`image_picker`), validasi aturan bisnis listing (BR-01 s.d. BR-06), unggah foto multipart, filter katalog, dan notifikasi *Listing Stale Alert*.

2. **Bayu Mutawakkil (`2411522023`) — Modul 2: Safe-Meet Point & Pertemuan + Backend**
   - **Models & Services:** `safe_meet_point.dart`, `meetup.dart`, `location_service.dart`, `maps_launcher_service.dart`, `meetup_repository.dart`, `haversine.dart`.
   - **Views:** `safe_meet_directory_screen.dart`, `safe_meet_detail_screen.dart`, `meetup_form_screen.dart`, `my_meetups_screen.dart`, `meetup_detail_screen.dart`.
   - **Tanggung Jawab Utama:** Peta OpenStreetMap titik temu Unand, perhitungan jarak GPS & penanganan izin lokasi, CRUD jadwal pertemuan, Google Maps Intent, *Meeting Reminder*, serta koordinasi pengembangan REST API backend.

3. **Muhammad Habib (`2411522024`) — Modul 3: Barter & Cash Top-Up + Backend & DevOps**
   - **Models & Services:** `barter_item.dart`, `barter_deal.dart`, `barter_service.dart`.
   - **ViewModel:** `barter_view_model.dart`.
   - **Views:** `barter_list_screen.dart`, `barter_negotiation_screen.dart`, `barter_confirmation_screen.dart`, `barter_item_selection_sheet.dart`, `barter_visuals.dart`.
   - **Tanggung Jawab Utama:** Alur pengajuan dan negosiasi *cash top-up*, implementasi *Dual-Confirmation* dan *Asset Locking*, *Barter Alert*, pengelolaan server produksi/Docker/Nginx, serta manajemen repositori & GitHub Actions release pipeline.

4. **Fadel Muhammad (`2411522029`) — Modul 4: Serah Terima QR & Reputasi**
   - **Models & Services:** `handover_token_model.dart`, `handover_proof_model.dart`, `review_model.dart`, `public_profile.dart`, `handover_service.dart`, `user_profile_service.dart`.
   - **ViewModels:** `handover_view_model.dart`, `public_profile_view_model.dart`.
   - **Views:** `serah_terima_qr_screen.dart`, `qr_scanner_screen.dart`, `handover_meetup_list_screen.dart`, `riwayat_transaksi_screen.dart`, `review_form_screen.dart`, `profil_reputasi_screen.dart`, `public_profile_screen.dart`.
   - **Tanggung Jawab Utama:** Siklus token QR sekali pakai (5 menit), validasi pemindaian QR (`mobile_scanner`), penerbitan bukti serah terima digital, ulasan permanen (1x edit dalam 7 hari), perhitungan skor reputasi, dan *Handover Success Alert*.

5. **Muhammad Racha Ardiwinata (`2411522020`) — Modul 5: Hibah & Klaim Berbasis Kebutuhan**
   - **Models & Services:** `social_grant.dart`, `grant_claim.dart`, `social_grant_service.dart`, `grant_claim_service.dart`, `grant_notification_service.dart`, `api_client.dart`.
   - **ViewModels:** `social_grant_viewmodel.dart`, `grant_claim_viewmodel.dart`.
   - **Views:** `katalog_hibah_screen.dart`, `ajukan_klaim_screen.dart`, `daftar_detail_klaim_screen.dart`.
   - **Tanggung Jawab Utama:** Katalog hibah sosial, formulir klaim berbasis urgensi & validasi justifikasi minimal 100 karakter, antrean prioritas donatur, persetujuan/penolakan klaim, dan *Claim Status Alert*.

---

### 5.3 Koordinasi Backend & Alur Kerja Tim

- **Backend REST API (`be-campusshift`):** Dikoordinasikan oleh **Bayu Mutawakkil** dan **Muhammad Habib**, mencakup perancangan skema Prisma/MySQL, endpoint seluruh modul (`auth`, `user`, `item`, `safemeet`, `meetup`, `barter`, `handover`, `review`, `claim`, `sync`), serta deployment Docker + Nginx.
- **Alur Kerja Git:** Setiap anggota bekerja di branch modul masing-masing (`modul-[nama]`), melakukan sinkronisasi dengan `main`, memastikan `flutter analyze` bebas error, lalu mengajukan *Pull Request* untuk digabungkan ke branch `main`.
- **Transparansi Pengembangan:** Setiap anggota mencatat riwayat penggunaan AI di `docs/ai_logs/` dan mengikuti standar kode MVVM serta kontrak API di `docs/api_contract.md` dan `docs/panduan/TEAM_GUIDELINES.md`.
