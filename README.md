# DompetMahasiswa

> *Catat, pahami, dan atur uang bulananmu.*

Aplikasi pencatat keuangan mahasiswa berbasis **Flutter & Dart** (target utama **Android**) untuk tugas akhir mata kuliah **Pemrograman Mobile — Departemen Teknik Informatika, Universitas Hasanuddin**.

---

## Identitas Kelompok

* **Kelompok:** Kelompok <Nomor> — Kelas <Kelas>
* **Repository:** `kelompok-<nomor>_Kelas-<kelas>_pemrograman_mobile`

| Peran | Nama Lengkap | NIM | Username GitHub | Tanggung Jawab Utama |
| :--- | :--- | :--- | :--- | :--- |
| **Anggota 1** — UI/UX & Presentation Lead | Muhammad Nur Ichsan Putra Adnan | `D121241105` | [@GSsolo](https://github.com/GSsolo) | Tema Material 3, 10 layar UI, widget reusable, F01, F02, F09, UI F10 |
| **Anggota 2** — Data & Integration Lead + Project Coordinator | Efraim | `<NIM Efraim>` | [@<username-efraim>](https://github.com/<username-efraim>) | REST API, Cloud Firestore, model `Rate` & `Bill`, F05, F07, F08, tata kelola repo |
| **Anggota 3** — Storage & Logic Lead | <Nama Lengkap Fajar> | `<NIM Fajar>` | [@<username-fajar>](https://github.com/<username-fajar>) | SQLite (`sqflite`), `AppPrefs`, repository & kalkulator keuangan, F03, F04, F06, query F10 |

---

## Fitur Utama

| ID | Fitur | Prioritas | PIC |
| :--- | :--- | :--- | :--- |
| **F01** | Onboarding dan Profil | Must | Putra |
| **F02** | Dashboard Ringkasan Keuangan | Must | Putra |
| **F03** | Catat Transaksi (CRUD SQLite) | Must | Fajar |
| **F04** | Kategori dan Anggaran Bulanan | Must | Fajar |
| **F05** | Konversi Kurs Mata Uang (Frankfurter REST API) | Must | Efraim |
| **F06** | Laporan Bulanan dan Grafik | Must | Fajar |
| **F07** | Cadangan Cloud (Firestore) dan Target Tabungan | Should | Efraim |
| **F08** | Pengingat Tagihan (REST CRUD mockapi.io) | Should | Efraim |
| **F09** | Pengaturan (Mode Gelap, Dialog Cupertino, Tentang) | Must | Putra |
| **F10** | Pencarian dan Filter Transaksi | Should | Putra & Fajar |

---

## Arsitektur Teknis

Aplikasi menerapkan arsitektur tiga lapisan (*Three-Layer Architecture*) sesuai Modul 6 Pemrograman Mobile:
1. **Presentation Layer (`lib/screens/`, `lib/widgets/`, `lib/theme/`):** Antarmuka Material 3 dengan manajemen state `setState()` dan `FutureBuilder`.
2. **Logic Layer (`lib/repositories/`, `lib/utils/`):** Kalkulasi saldo berbasis `amount_base` (IDR), status anggaran, dan pemformatan Rupiah/tanggal Indonesia.
3. **Data Layer (`lib/services/`, `lib/database/`, `lib/models/`):** Penyimpanan lokal SQLite (`sqflite`) & `SharedPreferences`, integrasi REST API (`http`), dan backup cloud (`cloud_firestore`).

---

## Cara Menjalankan Proyek (Lokal)

1. Pastikan **Flutter SDK 3.47.x** dan **Android SDK** sudah terpasang (`flutter doctor`).
2. Clone repository ini:
   ```bash
   git clone <URL_REPOSITORY_GITHUB>
   cd kelompok-<nomor>_Kelas-<kelas>_pemrograman_mobile

#### File 2: `.gitignore` (Lokasi: `DompetMahasiswa/.gitignore`)
Pastikan file `.gitignore` di root proyek mencakup konfigurasi standar Flutter berikut (dan **tidak** memblokir `google-services.json` maupun `firebase_options.dart` sesuai **Keputusan K-14**):

```gitignore
# Miscellaneous
*.class
*.log
*.pyc
*.swp
.DS_Store
.atom/
.buildlog/
.history
.svn/
migrate_working_dir/

# IntelliJ / Android Studio related
*.iml
*.ipr
*.iws
.idea/

# VS Code related
.vscode/

# Flutter/Dart/Pub related
**/doc/api/
**/ios/Flutter/.last_build_id
.dart_tool/
.flutter-plugins
.flutter-plugins-dependencies
.pub-cache/
.pub/
/build/

# Symbolication related
app.*.symbols

# Obfuscation related
app.*.map.json

# Android Studio will place build artifacts here
/android/app/debug
/android/app/profile
/android/app/release
/android/.gradle
/android/local.properties