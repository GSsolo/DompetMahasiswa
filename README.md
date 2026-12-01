# DOMPETMAHASISWA
### Catat, pahami, dan atur uang bulananmu.

Aplikasi pencatatan dan pengelolaan keuangan mahasiswa berbasis **Flutter dan Dart** dengan target utama perangkat Android.

DompetMahasiswa dikembangkan sebagai proyek mata kuliah **Pemrograman Mobile, Departemen Teknik Informatika, Universitas Hasanuddin**. Aplikasi ini dirancang untuk membantu mahasiswa mencatat pemasukan dan pengeluaran, mengelola anggaran bulanan, memantau kondisi keuangan, serta mengatur transaksi dengan mata uang yang berbeda dalam satu nilai dasar.

**Status proyek:** Pengembangan dan integrasi antarmodul masih berlangsung. Fondasi penyimpanan dan logika keuangan Fajar telah melalui pengujian lokal. Integrasi UI, REST API, dan Cloud Firestore tetap mengikuti proses pengembangan serta verifikasi tim.

---

## 1. Informasi Proyek

| Informasi | Keterangan |
|---|---|
| Nama aplikasi | DompetMahasiswa |
| Deskripsi | Aplikasi pencatatan dan pengelolaan keuangan mahasiswa |
| Mata kuliah | Pemrograman Mobile |
| Program studi | Teknik Informatika |
| Institusi | Universitas Hasanuddin |
| Platform utama | Android |
| Framework | Flutter |
| Bahasa pemrograman | Dart |
| Database lokal | SQLite |
| Penyimpanan preferensi | SharedPreferences |
| REST API | Frankfurter API dan mockapi.io |
| Cloud database | Firebase Cloud Firestore |
| Versi keputusan teknis | 1.1 — Final dan disahkan tim |
| Tanggal keputusan teknis | 1 Desember 2026 |
| Repository | https://github.com/GSsolo/DompetMahasiswa |

### 1.1 Latar Belakang

Mahasiswa umumnya memiliki sumber pemasukan dan kebutuhan pengeluaran yang beragam, seperti uang saku, beasiswa, pekerjaan paruh waktu, biaya kuliah, transportasi, makanan, dan kebutuhan sehari-hari lainnya.

Tanpa pencatatan yang teratur, mahasiswa dapat mengalami kesulitan mengetahui jumlah uang yang telah digunakan, mengontrol pengeluaran, serta menentukan apakah anggaran bulanan masih mencukupi.

Permasalahan tersebut menjadi dasar pengembangan DompetMahasiswa, yaitu aplikasi yang menyediakan pencatatan transaksi, pengelompokan kategori, pengaturan anggaran, laporan keuangan, dan sejumlah fitur pendukung pengelolaan keuangan mahasiswa.

### 1.2 Tujuan Pengembangan

1. Membantu mahasiswa mencatat pemasukan dan pengeluaran secara terstruktur.
2. Mempermudah pengelompokan transaksi berdasarkan kategori.
3. Membantu mahasiswa menetapkan dan memantau anggaran bulanan.
4. Menyediakan laporan keuangan berdasarkan data transaksi.
5. Mendukung pencatatan transaksi menggunakan beberapa mata uang dengan konversi ke IDR.
6. Menyediakan fitur pencadangan dan pemulihan data melalui cloud.
7. Membantu pengguna mengelola tagihan dan target tabungan.
8. Menerapkan materi Pemrograman Mobile Modul 1–6 dalam aplikasi yang dapat dikembangkan dan didemonstrasikan.

---

## 2. Tim Pengembang dan Pembagian Tanggung Jawab

Pengembangan DompetMahasiswa dilakukan oleh tiga anggota dengan pembagian tanggung jawab berdasarkan lapisan arsitektur aplikasi, yaitu Presentation, Data, dan Logic.

| Anggota | Identitas | Peran | Tanggung Jawab |
|---|---|---|---|
| Putra | Muhammad Nur Ichsan Putra Adnan — D121241105 — GitHub: GSsolo | UI/UX & Presentation Lead | Antarmuka, navigasi, onboarding, dashboard, pengaturan, dan UI pencarian |
| Efraim | Efraim | Data & Integration Lead; Project Coordinator | REST API, Cloud Firestore, Firebase, integrasi data, koordinasi repository dan merge |
| Fajar | D121241011 | Storage & Logic Lead | SQLite, repository, model transaksi, kategori, anggaran, kalkulator keuangan, laporan, dan query pencarian |

### 2.1 Putra — UI/UX & Presentation Lead

Bertanggung jawab atas pengembangan lapisan antarmuka dan presentasi aplikasi.

**Fitur yang ditangani:**
- F01 — Onboarding dan Profil.
- F02 — Dashboard.
- F09 — Pengaturan dan Tentang.
- Bagian antarmuka F10 — Pencarian dan Filter.

**Kepemilikan utama:**
- `lib/screens/`
- `lib/widgets/`
- `lib/theme/`
- `assets/`
- Bagian aset pada `pubspec.yaml`.

### 2.2 Efraim — Data & Integration Lead dan Project Coordinator

Bertanggung jawab atas layanan data eksternal, integrasi REST API, Firebase, Cloud Firestore, serta koordinasi pengembangan tim.

**Fitur yang ditangani:**
- F05 — Konversi Kurs.
- F07 — Backup Cloud dan Target Tabungan.
- F08 — Pengingat Tagihan REST CRUD.

**Kepemilikan utama:**
- `lib/services/`
- Model `Rate`, `Bill`, dan `ApiException`.
- Konfigurasi Firebase dan Firestore Rules.
- Integrasi REST API dan Cloud Firestore.

Sebagai Project Coordinator, Efraim juga bertanggung jawab mengelola repository, GitHub Issues/Projects, sinkronisasi tim, review Pull Request, dan merge akhir ke branch `main`.

### 2.3 Fajar — Storage & Logic Lead

Bertanggung jawab atas penyimpanan data lokal dan logika pengolahan keuangan aplikasi.

**Fitur yang ditangani:**
- F03 — Pencatatan Transaksi SQLite CRUD.
- F04 — Kategori dan Anggaran Bulanan.
- F06 — Laporan Bulanan.
- Bagian query dan logika F10 — Pencarian dan Filter.

**Kepemilikan utama:**
- `lib/database/`
- `lib/repositories/`
- `lib/utils/`
- Model `TransactionModel`, `Category`, dan `Budget`.

Fajar juga menyediakan pembungkus `AppPrefs`, kalkulator keuangan, formatter, serta fungsi repository yang digunakan oleh lapisan antarmuka dan integrasi cloud.

### 2.4 Koordinasi Antaranggota

Beberapa bagian proyek dikerjakan bersama dan harus dikoordinasikan sebelum diubah, terutama:

- `pubspec.yaml`
- `lib/main.dart`
- Routing dan navigasi aplikasi.

Setiap anggota wajib menggunakan branch fitur, membuat commit yang jelas, mengajukan Pull Request, serta melakukan review terhadap pekerjaan anggota lain.

---

## 3. Fitur Aplikasi

DompetMahasiswa memiliki sepuluh fitur utama berdasarkan spesifikasi proyek.

| ID | Fitur | Deskripsi | Prioritas | Penanggung Jawab |
|---|---|---|---|---|
| F01 | Onboarding dan Profil | Sambutan awal, input nama pengguna, dan penyimpanan profil | Must | Putra |
| F02 | Dashboard | Menampilkan saldo, pemasukan, pengeluaran, transaksi terbaru, dan ringkasan anggaran | Must | Putra |
| F03 | Catat Transaksi | Menambah, melihat, mengubah, dan menghapus transaksi | Must | Fajar |
| F04 | Kategori dan Anggaran | Pengelompokan transaksi dan pengaturan batas anggaran bulanan | Must | Fajar |
| F05 | Konversi Kurs | Mengambil kurs referensi harian terbaru dan mengonversi nominal ke IDR | Must | Efraim |
| F06 | Laporan Bulanan | Ringkasan pemasukan, pengeluaran, dan pengeluaran berdasarkan kategori | Must | Fajar |
| F07 | Backup Cloud dan Target Tabungan | Pencadangan, pemulihan data, serta pengelolaan target tabungan | Should | Efraim |
| F08 | Pengingat Tagihan | Pengelolaan tagihan melalui REST API | Should | Efraim |
| F09 | Pengaturan dan Tentang | Pengaturan tema, informasi aplikasi, dan preferensi pengguna | Must | Putra |
| F10 | Pencarian dan Filter | Pencarian transaksi berdasarkan kata kunci, kategori, tipe, dan tanggal | Should | Putra (UI), Fajar (query) |

**Keterangan prioritas:**
- **Must:** Fitur wajib untuk Minimum Viable Product (MVP).
- **Should:** Fitur yang sangat dianjurkan untuk melengkapi aplikasi.

### 3.1 Ketentuan Mata Uang

Mata uang dasar aplikasi pada versi MVP ditetapkan secara permanen sebagai **IDR**.

Pengguna dapat mencatat transaksi menggunakan mata uang yang didukung, tetapi nilai transaksi akan dikonversi ke IDR dan disimpan pada kolom `amount_base`.

Dengan demikian, saldo, anggaran, dan laporan dapat dihitung secara konsisten tanpa menjumlahkan nominal dari mata uang yang berbeda secara langsung.

---

## 4. Teknologi dan Dependensi

### 4.1 Teknologi Utama

| Teknologi | Kegunaan |
|---|---|
| Flutter | Framework pengembangan aplikasi mobile |
| Dart | Bahasa pemrograman aplikasi |
| Material 3 | Sistem desain antarmuka |
| SQLite | Penyimpanan transaksi, kategori, dan anggaran secara lokal |
| sqflite | Penghubung aplikasi Flutter dengan SQLite |
| SharedPreferences | Penyimpanan preferensi sederhana |
| REST API | Komunikasi dengan layanan kurs dan tagihan |
| Firebase Cloud Firestore | Penyimpanan backup dan target tabungan |
| intl | Format angka, mata uang, dan tanggal |
| setState() | Pengelolaan state antarmuka |
| FutureBuilder | Menampilkan hasil operasi asynchronous |

### 4.2 Dependensi Flutter

Dependensi yang tercatat pada konfigurasi proyek saat pemeriksaan terakhir:

**Dependencies:**

| Package | Versi/Konfigurasi | Kegunaan |
|---|---|---|
| flutter | SDK | Framework utama |
| cupertino_icons | ^1.0.8 | Ikon bergaya Cupertino |
| sqflite | ^2.4.6 | Database SQLite |
| path | ^1.9.1 | Pengelolaan path database |
| shared_preferences | ^2.5.6 | Penyimpanan preferensi |
| intl | ^0.20.3 | Format angka dan tanggal |

**Dev Dependencies:**

| Package | Versi/Konfigurasi | Kegunaan |
|---|---|---|
| flutter_test | SDK | Pengujian aplikasi |
| flutter_lints | ^6.0.0 | Aturan analisis kode Dart |
| sqflite_common_ffi | ^2.4.7 | Dukungan pengujian SQLite menggunakan FFI |

**Dependensi integrasi yang perlu dicocokkan dengan implementasi Efraim:**

- `http` — komunikasi REST API.
- `firebase_core` — inisialisasi Firebase.
- `cloud_firestore` — integrasi Cloud Firestore.

Ketiga package tersebut merupakan kebutuhan integrasi sesuai rancangan teknis. Keberadaan dan versi finalnya harus mengikuti perubahan `pubspec.yaml` yang disepakati dan diintegrasikan oleh tim.

**Dependensi opsional:**

- `fl_chart` — dapat digunakan untuk visualisasi grafik laporan. Package ini bukan dependensi wajib; grafik dapat menggunakan widget Flutter apabila belum ditambahkan.

---

## 5. Arsitektur dan Struktur Folder

DompetMahasiswa menggunakan pendekatan pemisahan tanggung jawab berdasarkan tiga lapisan utama.

### 5.1 Presentation Layer

Lapisan antarmuka yang berhubungan langsung dengan pengguna.

Tanggung jawab:
- Menampilkan halaman aplikasi.
- Mengelola navigasi.
- Menampilkan formulir dan interaksi pengguna.
- Menampilkan loading, empty state, dan error state.
- Menghubungkan tampilan dengan repository atau service.

Folder utama:
- `lib/screens/`
- `lib/widgets/`
- `lib/theme/`

### 5.2 Logic Layer

Lapisan yang menangani aturan dan pengolahan data aplikasi.

Tanggung jawab:
- Mengelola operasi repository.
- Menghitung saldo dan total transaksi.
- Menghitung anggaran.
- Menghasilkan laporan bulanan.
- Menjalankan pencarian dan filter transaksi.
- Melakukan konversi dan validasi nilai dasar keuangan.

Folder utama:
- `lib/repositories/`
- `lib/utils/`

### 5.3 Data Layer

Lapisan yang menangani penyimpanan lokal dan layanan data eksternal.

Tanggung jawab:
- Mengelola database SQLite.
- Menyimpan preferensi pengguna.
- Mengambil data dari REST API.
- Mengelola backup dan restore melalui Cloud Firestore.

Folder utama:
- `lib/database/`
- `lib/services/`

### 5.4 Struktur Folder Proyek

Struktur berikut merupakan struktur target berdasarkan keputusan teknis proyek. File integrasi yang belum dikerjakan atau belum digabungkan tidak dianggap telah tersedia hanya karena tercantum dalam rancangan.

```text
DompetMahasiswa/
│
├── android/
├── assets/
│   ├── images/
│   └── icons/
│
├── lib/
│   ├── main.dart
│   │
│   ├── database/
│   │   ├── db_helper.dart
│   │   └── app_prefs.dart
│   │
│   ├── models/
│   │   ├── transaction_model.dart
│   │   ├── category.dart
│   │   ├── budget.dart
│   │   ├── rate.dart
│   │   ├── bill.dart
│   │   └── api_exception.dart
│   │
│   ├── repositories/
│   │   ├── transaction_repository.dart
│   │   └── budget_repository.dart
│   │
│   ├── services/
│   │   ├── exchange_rate_service.dart
│   │   ├── bill_service.dart
│   │   └── firestore_service.dart
│   │
│   ├── utils/
│   │   ├── finance_calculator.dart
│   │   ├── app_constants.dart
│   │   └── app_formatter.dart
│   │
│   ├── theme/
│   │   └── app_theme.dart
│   │
│   ├── screens/
│   │   ├── onboarding_screen.dart
│   │   ├── home_screen.dart
│   │   ├── add_transaction_screen.dart
│   │   ├── history_screen.dart
│   │   ├── budget_screen.dart
│   │   ├── rate_screen.dart
│   │   ├── report_screen.dart
│   │   ├── bills_screen.dart
│   │   ├── savings_cloud_screen.dart
│   │   └── settings_screen.dart
│   │
│   └── widgets/
│       ├── balance_card.dart
│       ├── transaction_card.dart
│       ├── category_badge.dart
│       ├── state_views.dart
│       └── app_drawer.dart
│
├── test/
│   ├── finance_calculator_test.dart
│   └── database_repository_test.dart
│
├── firestore.rules
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

---

## 6. Dokumentasi Database dan Logika Aplikasi

Bagian ini mendokumentasikan fondasi penyimpanan dan logika keuangan yang menjadi tanggung jawab Fajar.

### 6.1 Database SQLite

Database lokal menggunakan SQLite melalui package `sqflite`.

Terdapat tiga tabel utama:

1. `categories`
2. `transactions`
3. `budgets`

#### A. Tabel `categories`

Menyimpan kategori pemasukan dan pengeluaran.

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | INTEGER | Primary key |
| name | TEXT | Nama kategori |
| icon | TEXT | Nama/kunci ikon |
| type | TEXT | `income` atau `expense` |

#### B. Tabel `transactions`

Menyimpan catatan transaksi pengguna.

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | INTEGER | Primary key autoincrement |
| type | TEXT | `income` atau `expense` |
| amount | REAL | Nominal asli transaksi |
| currency | TEXT | Kode mata uang transaksi |
| amount_base | INTEGER | Nilai konversi dalam IDR |
| category_id | INTEGER | Foreign key ke kategori |
| note | TEXT | Catatan transaksi |
| date | TEXT | Tanggal transaksi, `yyyy-MM-dd` |

Kolom `amount_base` merupakan bagian penting dari desain database. Kolom tersebut digunakan untuk menyimpan nilai transaksi dalam mata uang dasar IDR.

#### C. Tabel `budgets`

Menyimpan batas anggaran per kategori setiap bulan.

| Kolom | Tipe | Keterangan |
|---|---|---|
| id | INTEGER | Primary key autoincrement |
| category_id | INTEGER | Foreign key ke kategori |
| month | TEXT | Periode anggaran `yyyy-MM` |
| limit_amount | INTEGER | Batas anggaran dalam IDR |

#### D. Aturan Database

- Foreign key harus diaktifkan melalui `PRAGMA foreign_keys = ON` pada `onConfigure`.
- Relasi kategori pada transaksi dan anggaran menggunakan `ON DELETE RESTRICT`.
- Nominal transaksi wajib lebih besar dari nol.
- `amount_base` wajib lebih besar dari nol.
- `limit_amount` wajib lebih besar dari nol.
- Kombinasi `category_id` dan `month` pada anggaran harus unik.
- Kategori yang masih digunakan oleh transaksi atau anggaran tidak boleh dihapus.

### 6.2 Kategori Bawaan

Database memiliki 12 kategori bawaan dengan ID permanen.

| ID | Nama Kategori | Tipe |
|---:|---|---|
| 1 | Makan | expense |
| 2 | Transportasi | expense |
| 3 | Kuliah | expense |
| 4 | Hiburan | expense |
| 5 | Belanja | expense |
| 6 | Kesehatan | expense |
| 7 | Tagihan | expense |
| 8 | Lainnya | expense |
| 9 | Uang Saku | income |
| 10 | Kerja Paruh Waktu | income |
| 11 | Beasiswa | income |
| 12 | Lainnya | income |

ID kategori tersebut tidak boleh diubah karena menjadi acuan relasi pada tabel transaksi dan anggaran.

### 6.3 Model Data

Model transaksi dan data lokal menggunakan pendekatan Pure Dart Class agar tidak bergantung langsung pada package database atau cloud.

#### A. TransactionModel

File: `lib/models/transaction_model.dart`

Atribut:
- `int? id`
- `String type`
- `double amount`
- `String currency`
- `int amountBase`
- `int categoryId`
- `String note`
- `String date`

Method:
- `toMap()`
- `fromMap()`

Key Map menggunakan format snake_case, seperti `amount_base` dan `category_id`.

#### B. Category

File: `lib/models/category.dart`

Atribut:
- `int? id`
- `String name`
- `String icon`
- `String type`

#### C. Budget

File: `lib/models/budget.dart`

Atribut:
- `int? id`
- `int categoryId`
- `String month`
- `int limitAmount`

### 6.4 TransactionRepository

File: `lib/repositories/transaction_repository.dart`

Repository menjadi penghubung antara aplikasi dan database transaksi.

Operasi yang disediakan berdasarkan kontrak teknis:

| Method | Fungsi |
|---|---|
| `insertTransaction(tx)` | Menambahkan transaksi |
| `updateTransaction(tx)` | Memperbarui transaksi |
| `deleteTransaction(id)` | Menghapus transaksi |
| `getAllTransactions()` | Mengambil seluruh transaksi |
| `getRecentTransactions(limit)` | Mengambil transaksi terbaru |
| `getTransactionsByMonth(month)` | Mengambil transaksi berdasarkan bulan |
| `searchTransactions(...)` | Mencari dan memfilter transaksi |
| `replaceAllTransactions(list)` | Mengganti seluruh transaksi secara atomik untuk proses restore |

Pengambilan seluruh transaksi menggunakan urutan tanggal terbaru terlebih dahulu, dengan ID sebagai pengurutan tambahan.

#### Pencarian dan Filter F10

F10 dibagi antara Putra dan Fajar:

- Putra menangani search bar, filter kategori, tipe transaksi, dan pemilih rentang tanggal.
- Fajar menyediakan fungsi query SQLite melalui `TransactionRepository.searchTransactions()`.

Parameter pencarian:

```dart
searchTransactions({
  String? keyword,
  int? categoryId,
  String? type,
  String? startDate,
  String? endDate,
})
```

Seluruh parameter bersifat opsional dan query harus menggunakan parameter binding, bukan menyusun input pengguna secara langsung ke dalam SQL.

### 6.5 BudgetRepository

File: `lib/repositories/budget_repository.dart`

Operasi utama:

| Method | Fungsi |
|---|---|
| `getCategories({type})` | Mengambil kategori berdasarkan tipe |
| `getBudgetsByMonth(month)` | Mengambil anggaran berdasarkan bulan |
| `upsertBudget(budget)` | Menambahkan atau memperbarui anggaran |
| `deleteBudget(id)` | Menghapus anggaran |

Operasi `upsertBudget()` mengikuti kombinasi unik `category_id` dan `month`, sehingga satu kategori hanya memiliki satu batas anggaran pada periode yang sama.

### 6.6 Kalkulator dan Laporan Keuangan

File utama: `lib/utils/finance_calculator.dart`

Kalkulator keuangan digunakan untuk mengolah data transaksi menjadi informasi keuangan yang dapat ditampilkan pada aplikasi.

Penghitungan meliputi:
- Total saldo.
- Total pemasukan.
- Total pengeluaran.
- Ringkasan transaksi bulanan.
- Pengeluaran berdasarkan kategori.
- Perbandingan pengeluaran dan anggaran.
- Data pendukung laporan bulanan.

**Aturan penting:** seluruh agregasi saldo, anggaran, dan laporan harus menggunakan `amountBase`, bukan menjumlahkan `amount` dari mata uang yang berbeda.

Dengan aturan tersebut, transaksi IDR, USD, EUR, dan mata uang lainnya dapat dibandingkan dalam satu nilai dasar yang konsisten.

### 6.7 Konversi Nilai ke IDR

Mata uang dasar MVP ditetapkan sebagai IDR.

Aturan konversi:

```dart
amountBase = (amount * rate).round();
```

Jika transaksi menggunakan IDR:

```dart
amountBase = amount.round();
```

Hasil akhir wajib memenuhi:

```text
amountBase >= 1
```

Jika hasil konversi kurang dari satu rupiah, input harus ditolak dengan pesan:

> Nominal terlalu kecil setelah dikonversi ke IDR.

### 6.8 AppPrefs — SharedPreferences

File: `lib/database/app_prefs.dart`

Seluruh akses SharedPreferences harus melalui pembungkus `AppPrefs`, bukan dengan memanggil `SharedPreferences.getInstance()` secara langsung dari setiap layar atau service.

Terdapat tujuh key resmi:

| Key | Tipe | Default | Fungsi |
|---|---|---|---|
| `onboarded` | bool | false | Status onboarding |
| `user_name` | String | '' | Nama pengguna |
| `base_currency` | String | 'IDR' | Mata uang dasar aplikasi |
| `dark_mode` | bool | false | Preferensi tema |
| `last_pair` | String | '' | Pasangan mata uang terakhir |
| `last_rate_json` | String | '' | Cache kurs terakhir |
| `backup_code` | String | '' | Kode pemulihan cloud |

Key tersebut digunakan bersama oleh anggota tim sesuai kepemilikan fiturnya.

### 6.9 Restore Transaksi Secara Atomik

Pemulihan backup harus mengganti seluruh transaksi lokal, bukan menambahkan transaksi cloud di atas transaksi yang sudah ada.

Operasi dilakukan melalui:

```dart
replaceAllTransactions(List<TransactionModel> transactions)
```

Proses penggantian harus berada dalam satu transaksi SQLite (`db.transaction`).

Tujuannya adalah menjaga konsistensi database. Apabila proses restore gagal di tengah jalan, perubahan harus dibatalkan sehingga data lokal tidak tertinggal dalam kondisi setengah terhapus atau setengah terganti.

---

## 7. Dokumentasi API dan Cloud Firestore

Bagian ini menjelaskan kontrak integrasi yang menjadi tanggung jawab Efraim. Kontrak teknisnya telah ditetapkan dalam keputusan v1.1, sedangkan status implementasi dan pengujian aktual mengikuti bukti integrasi tim.

### 7.1 Frankfurter API — Konversi Kurs

Fitur: **F05 — Konversi Kurs**

Layanan yang digunakan:

- Nama: Frankfurter API.
- Domain: `api.frankfurter.app`.
- Metode komunikasi: HTTP GET.
- Fungsi: mengambil kurs referensi harian terbaru.

Aplikasi menggunakan istilah **kurs referensi harian terbaru**, bukan kurs real-time, dan menampilkan tanggal kurs yang diperoleh.

Kontrak service:

```dart
Future<Rate> fetchRate({
  required String from,
  required String to,
});
```

Penanganan respons:

| Kondisi | Penanganan |
|---|---|
| HTTP 200 | Parse JSON, simpan cache ke `last_rate_json`, dan kembalikan objek Rate |
| HTTP 4xx | Lempar `ApiException` sesuai status |
| HTTP 5xx | Lempar `ApiException` dengan pesan server bermasalah |
| SocketException | Lempar `ApiException` untuk kondisi tidak ada koneksi |
| TimeoutException | Lempar `ApiException` untuk kondisi koneksi melewati batas waktu |

Timeout request ditetapkan selama 10 detik.

Ketika koneksi gagal, antarmuka menyediakan:
- Tombol **Coba Lagi**.
- Tombol **Gunakan Kurs Tersimpan**, jika cache tersedia.

Model `Rate` memiliki atribut:

- `from`
- `to`
- `rate`
- `date`
- `fetchedAt`

Model tersebut menyediakan `fromJson()`, `toJson()`, dan `convertToBase(double amount)`.

### 7.2 mockapi.io — Pengingat Tagihan

Fitur: **F08 — Pengingat Tagihan REST CRUD**

Layanan yang digunakan adalah mockapi.io dengan resource `/bills`.

Service menyediakan operasi:

| Operasi | HTTP Method | Status Berhasil |
|---|---|---|
| Mengambil seluruh tagihan | GET | 200 |
| Menambahkan tagihan | POST | 200 atau 201 |
| Memperbarui tagihan | PUT | 200 |
| Menghapus tagihan | DELETE | 200 atau 204 |

Timeout request ditetapkan selama 10 detik.

Endpoint resource harus mengikuti konfigurasi project mockapi.io yang digunakan oleh tim. URL project tidak ditetapkan di dokumentasi ini agar tidak menggunakan alamat endpoint yang belum diverifikasi.

Model `Bill` memiliki atribut:

- `id`
- `title`
- `amount`
- `dueDate`
- `isPaid`
- `note`

Key JSON mengikuti format snake_case, termasuk `due_date` dan `is_paid`.

### 7.3 Firebase Cloud Firestore — Backup dan Target Tabungan

Fitur: **F07 — Backup Cloud dan Target Tabungan**

Cloud Firestore digunakan untuk menyimpan cadangan transaksi dan data target tabungan.

Struktur dokumen final:

```text
backups/
└── {kode_pemulihan}/
    ├── months/
    │   └── {yyyy-MM}
    │
    └── savings_goals/
        └── {id}
```

Dokumen induk `backups/{kode_pemulihan}` menyimpan metadata backup, sedangkan subkoleksi `months` menyimpan transaksi berdasarkan bulan dan `savings_goals` menyimpan target tabungan.

#### A. Kode Pemulihan

Kode pemulihan terdiri dari 12 karakter dan dibuat menggunakan generator acak aman (`Random.secure()`).

Alfabet yang ditetapkan:

```text
ABCDEFGHJKLMNPQRSTUVWXYZ23456789
```

Kode tersebut digunakan untuk menemukan backup pengguna tanpa menggunakan Firebase Authentication pada rancangan MVP.

#### B. Backup Data

Method:

```dart
backupAllData(List<TransactionModel> transactions)
```

Alur backup:
1. Mengambil seluruh transaksi lokal.
2. Mengelompokkan transaksi berdasarkan bulan menggunakan format `yyyy-MM`.
3. Menulis dokumen setiap bulan ke subkoleksi `months`.
4. Menggunakan `WriteBatch` untuk penulisan dokumen bulanan.
5. Memperbarui metadata dokumen induk.

Metadata induk mencakup:

- `schema_version: 1`
- `base_currency: 'IDR'`
- `backed_up_at`
- `transaction_count`
- `months`

#### C. Restore Data

Method:

```dart
fetchBackupForRestore(String inputCode)
```

Proses restore harus:
1. Memvalidasi kode pemulihan 12 karakter.
2. Memeriksa `schema_version == 1`.
3. Memeriksa `base_currency == 'IDR'`.
4. Mengambil transaksi dari seluruh subkoleksi bulan.
5. Mengirim data ke `TransactionRepository.replaceAllTransactions()`.
6. Mengganti seluruh transaksi lokal secara atomik setelah pengguna menyetujui konfirmasi.

Konfirmasi restore menggunakan `showCupertinoDialog`.

#### D. Target Tabungan

Target tabungan dikelola secara manual melalui fitur Target Tabungan dan Cloud.

Kontrak operasi:

- `getSavingsGoals(String code)`
- `addSavingsGoal(...)`
- `addDepositToGoal(String code, String goalId, int additionalAmount)`
- `deleteSavingsGoal(...)`

Setoran target tabungan dilakukan secara manual melalui tombol **Tambah Setoran**. Setoran tidak otomatis dihubungkan dengan transaksi lokal.

### 7.4 Firestore Security Rules

Keamanan Firestore merupakan bagian penting dari integrasi cloud.

Ketentuan final:
1. Tidak menggunakan aturan terbuka seperti `allow read, write: if true`.
2. Operasi `list` pada koleksi induk `backups` dilarang.
3. Akses dokumen harus mengikuti pola ID kode pemulihan 12 karakter.
4. Format dokumen bulan harus mengikuti pola `yyyy-MM`.
5. Firestore Rules harus dikunci dan diverifikasi sebelum PR Firebase pertama digabungkan ke `main`.

File konfigurasi Firebase yang ditetapkan untuk digunakan bersama adalah:

- `google-services.json`
- `firebase_options.dart`

Kedua file tersebut dapat di-commit sesuai keputusan teknis K-14, dengan syarat Firestore Security Rules sudah dikunci sebelum integrasi Firebase digabungkan.

### 7.5 Penanganan Error API

Penanganan error API menggunakan model `ApiException`.

Atribut:
- `message`
- `statusCode`

Kondisi yang harus ditangani meliputi:
- HTTP 4xx.
- HTTP 5xx.
- SocketException.
- TimeoutException.
- Respons JSON yang tidak sesuai.
- Kode pemulihan tidak valid.
- Data backup yang tidak memenuhi validasi.

Pesan error ditampilkan dengan bahasa yang mudah dipahami pengguna.

---

## 8. Desain Antarmuka dan Navigasi

### 8.1 Konsep Desain

Antarmuka DompetMahasiswa dirancang menggunakan Material Design 3 dengan gaya modern, bersih, dan mudah digunakan.

Arah desain:
- Palet warna hijau-teal.
- Tampilan kartu dengan hierarki informasi yang jelas.
- Tipografi yang mudah dibaca.
- Tema terang dan gelap.
- Empty state untuk data yang belum tersedia.
- Error state dengan pesan yang ramah.
- Layout responsif menggunakan `MediaQuery`.

Warna utama yang ditetapkan:

```dart
Color(0xFF00796B)
```

### 8.2 Sepuluh Layar Resmi

Berdasarkan keputusan teknis K-16, terdapat sepuluh file layar resmi:

| No. | File | Fungsi |
|---:|---|---|
| 1 | `onboarding_screen.dart` | Sambutan dan pengisian profil awal |
| 2 | `home_screen.dart` | Dashboard dan ringkasan keuangan |
| 3 | `add_transaction_screen.dart` | Formulir transaksi |
| 4 | `history_screen.dart` | Riwayat dan pencarian transaksi |
| 5 | `budget_screen.dart` | Pengelolaan anggaran |
| 6 | `rate_screen.dart` | Konversi kurs |
| 7 | `report_screen.dart` | Laporan bulanan |
| 8 | `bills_screen.dart` | Pengelolaan tagihan |
| 9 | `savings_cloud_screen.dart` | Backup cloud dan target tabungan |
| 10 | `settings_screen.dart` | Pengaturan dan informasi aplikasi |

### 8.3 Navigasi

Navigasi utama menggunakan:
- `Drawer` pada `HomeScreen`.
- `FloatingActionButton` untuk membuka halaman tambah transaksi.
- `Navigator` untuk berpindah antarlayar.

### 8.4 Reusable Widgets

Komponen yang direncanakan untuk digunakan kembali:

- `balance_card.dart`
- `transaction_card.dart`
- `category_badge.dart`
- `state_views.dart`
- `app_drawer.dart`

`state_views.dart` menyediakan tampilan:
- `LoadingView`
- `EmptyView`
- `ErrorView`

### 8.5 Dialog dan Responsivitas

Operasi destruktif wajib meminta konfirmasi sebelum dijalankan.

Operasi tersebut meliputi:
- Menghapus transaksi.
- Menghapus anggaran.
- Menghapus tagihan.
- Memulihkan backup yang mengganti seluruh transaksi lokal.

Konfirmasi menggunakan `showCupertinoDialog`.

Responsivitas antarmuka menggunakan:

```dart
MediaQuery.of(context).size
```

untuk menyesuaikan ukuran kartu, grid, dan dialog terhadap ukuran layar perangkat.

---

## 9. Mengapa Menggunakan Flutter?

Flutter dipilih sebagai framework pengembangan DompetMahasiswa karena mendukung pengembangan aplikasi mobile menggunakan satu basis kode, memiliki sistem widget yang fleksibel, serta menyediakan integrasi dengan penyimpanan lokal dan layanan eksternal.

### 9.1 Perbandingan Teknologi

| Kriteria | Native Android | React Native | Flutter |
|---|---|---|---|
| Bahasa utama | Kotlin/Java | JavaScript/TypeScript | Dart |
| Pendekatan pengembangan | Native Android | Cross-platform | Cross-platform |
| Sistem antarmuka | Android UI Toolkit | Komponen native melalui bridge | Widget Flutter |
| Konsistensi tampilan | Mengikuti komponen Android | Bergantung pada implementasi dan platform | Dapat dikendalikan melalui widget |
| Pengembangan Android | Didukung | Didukung | Didukung |
| Integrasi SQLite | Didukung melalui library | Didukung melalui package | Didukung melalui package |
| Ekosistem pengembangan | Android Studio | Node.js dan tooling terkait | Flutter SDK dan Dart |

### 9.2 Alasan Pemilihan

Flutter sesuai dengan kebutuhan proyek karena:

1. **Satu basis kode:** Mempermudah pengembangan aplikasi dengan satu basis kode Dart.
2. **Widget yang fleksibel:** Memungkinkan pembuatan antarmuka menggunakan Material Design 3.
3. **Pengembangan antarmuka:** Mendukung penyusunan widget secara terstruktur dan reusable.
4. **Integrasi penyimpanan:** Dapat menggunakan SQLite melalui `sqflite` dan SharedPreferences.
5. **Integrasi layanan eksternal:** Mendukung komunikasi REST API dan Firebase melalui package yang sesuai.
6. **Kesesuaian pembelajaran:** Mendukung penerapan konsep widget, state, navigasi, asynchronous programming, dan pengelolaan data dalam materi Pemrograman Mobile.

Pemilihan Flutter juga mempertimbangkan kebutuhan proyek untuk menghasilkan aplikasi Android yang terstruktur, dapat diuji, dan mudah dikembangkan secara kolaboratif.

---

## 10. Instalasi dan Menjalankan Proyek

### 10.1 Persyaratan

Sebelum menjalankan proyek, pastikan perangkat pengembangan memiliki:

- Flutter SDK.
- Dart SDK yang sesuai dengan Flutter.
- Android Studio atau Android SDK.
- Emulator Android atau perangkat Android fisik.
- Git.
- Koneksi internet untuk mengambil dependensi dan mengakses layanan eksternal.

Periksa instalasi Flutter menggunakan:

```bash
flutter doctor
```

### 10.2 Clone Repository

Jalankan perintah:

```bash
git clone https://github.com/GSsolo/DompetMahasiswa.git
```

Masuk ke direktori proyek:

```bash
cd DompetMahasiswa
```

### 10.3 Mengambil Dependensi

Jalankan:

```bash
flutter pub get
```

Perintah ini digunakan untuk mengunduh dependensi yang tercantum dalam `pubspec.yaml`.

### 10.4 Menjalankan Aplikasi

Periksa perangkat yang tersedia:

```bash
flutter devices
```

Jalankan aplikasi:

```bash
flutter run
```

Untuk menjalankan pada perangkat tertentu:

```bash
flutter run -d <device_id>
```

Ganti `<device_id>` dengan ID emulator atau perangkat Android yang tersedia.

### 10.5 Menjalankan Pengujian

Menjalankan seluruh pengujian:

```bash
flutter test
```

Memeriksa kualitas kode:

```bash
flutter analyze
```

### 10.6 Membuat APK

Untuk membuat APK debug:

```bash
flutter build apk --debug
```

Untuk membuat APK release:

```bash
flutter build apk --release
```

APK hasil build berada pada direktori:

```text
build/app/outputs/flutter-apk/
```

APK debug dan APK release merupakan hasil build yang berbeda. Keberhasilan build debug tidak otomatis membuktikan APK release telah berhasil dibuat.

---

## 11. Pengujian dan Verifikasi

Pengujian dilakukan untuk memastikan fondasi aplikasi, database, dan logika keuangan berjalan sesuai kontrak teknis.

### 11.1 Hasil Pengujian Lokal

Berdasarkan pemeriksaan terbaru pada lingkungan pengembangan Fajar:

| Pemeriksaan | Hasil | Keterangan |
|---|---|---|
| `flutter pub get` | Berhasil | Dependensi berhasil diselesaikan |
| `flutter test` | Lulus | 31 pengujian berhasil |
| `flutter analyze` | Bersih | Tidak ditemukan masalah analisis |
| `flutter build apk --debug` | Berhasil | APK debug berhasil dibuat |
| Instalasi dan peluncuran emulator | Berhasil | Aplikasi berhasil dijalankan |
| Verifikasi UI DompetMahasiswa terintegrasi | Belum selesai | Emulator masih menampilkan Flutter Demo Home Page |

Hasil tersebut merupakan hasil pemeriksaan pada lingkungan pengembangan lokal, bukan bukti bahwa seluruh fitur tim sudah terintegrasi.

### 11.2 Cakupan Pengujian

Pengujian lokal mencakup fondasi database, model, repository, dan kalkulator keuangan.

Cakupan pengujian database dan repository meliputi:
- Seed kategori bawaan.
- ID dan tipe kategori.
- Validasi nominal transaksi.
- Relasi foreign key.
- Larangan menghapus kategori yang masih direferensikan.
- Keunikan anggaran berdasarkan kategori dan bulan.
- Operasi transaksi dan anggaran.

Cakupan pengujian kalkulator meliputi:
- Perhitungan nilai dasar IDR.
- Penghitungan pemasukan dan pengeluaran.
- Perhitungan saldo.
- Pengolahan laporan bulanan.

### 11.3 Catatan Widget Test

File `test/widget_test.dart` masih merupakan widget test bawaan scaffold Flutter.

Pengujian tersebut belum dapat dianggap sebagai pengujian antarmuka DompetMahasiswa yang sebenarnya. Setelah integrasi UI Putra selesai, widget test perlu disesuaikan dengan tampilan dan alur aplikasi yang sudah terintegrasi.

### 11.4 Hasil Build APK Debug

Perintah yang berhasil dijalankan:

```bash
flutter build apk --debug
```

Lokasi hasil build:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

Build debug berhasil dibuat. Namun, keberhasilan build belum membuktikan seluruh fitur aplikasi telah terhubung.

### 11.5 Catatan Integrasi Emulator

Pada pemeriksaan emulator, aplikasi berhasil dipasang dan dijalankan. Akan tetapi, halaman yang tampil masih berupa **Flutter Demo Home Page**.

Hal ini menunjukkan bahwa integrasi `main.dart`, navigasi, dan antarmuka DompetMahasiswa masih perlu diselesaikan bersama Putra dan anggota tim lainnya.

Karena itu, hasil emulator tersebut tidak dicatat sebagai demonstrasi final DompetMahasiswa.

### 11.6 Skenario Pengujian Akhir Tim

Berikut sepuluh skenario utama yang harus diverifikasi sebelum proyek dinyatakan siap:

| No. | Skenario | Penanggung Jawab Utama | Status |
|---:|---|---|---|
| 1 | Tambah, ubah, hapus transaksi dan saldo ter-update | Fajar | Perlu uji end-to-end |
| 2 | Data transaksi tetap tersedia setelah aplikasi dibuka ulang | Fajar | Perlu uji end-to-end |
| 3 | Anggaran dilampaui dan peringatan ditampilkan | Fajar | Perlu uji end-to-end |
| 4 | Kurs online menampilkan Loading lalu Success | Efraim | Perlu verifikasi integrasi |
| 5 | Kurs offline menampilkan Error dan tombol coba lagi | Efraim | Perlu verifikasi integrasi |
| 6 | Input tidak valid ditolak dengan pesan yang sesuai | Fajar | Perlu uji end-to-end |
| 7 | Mode gelap tetap tersimpan setelah restart | Putra | Perlu verifikasi integrasi |
| 8 | Backup dan restore Firestore berhasil | Efraim | Perlu verifikasi integrasi |
| 9 | CRUD tagihan REST dan penanganan status HTTP berjalan | Efraim | Perlu verifikasi integrasi |
| 10 | Empty state ditampilkan dengan benar | Putra dan Fajar | Perlu uji end-to-end |

Pengujian akhir dilakukan melalui emulator dan minimal satu perangkat Android nyata.

### 11.7 Dokumentasi Log Pengujian

File log yang digunakan selama pemeriksaan lokal:

```text
analyze-log.txt
build-log.txt
test-log.txt
```

File log merupakan artefak pemeriksaan lokal. File tersebut tidak otomatis menjadi bagian dari repository atau distribusi aplikasi.

---

## 12. Aturan Git dan Kolaborasi GitHub

Pengembangan dilakukan secara kolaboratif menggunakan Git dan GitHub.

### 12.1 Branching

Branch fitur menggunakan format:

```text
feat/<fitur>-<nama>
```

Contoh:

```text
feat/sqlite-crud-fajar
feat/ui-putra
feat/kurs-service-efraim
```

Setiap anggota mengerjakan fitur pada branch masing-masing agar perubahan lebih mudah ditinjau dan konflik dapat diminimalkan.

### 12.2 Format Commit

Format commit yang digunakan:

```text
feat: menambahkan fitur baru
fix: memperbaiki kesalahan
docs: memperbarui dokumentasi
refactor: merapikan struktur kode
style: memperbaiki format kode
test: menambahkan atau memperbarui pengujian
```

Contoh:

```bash
git commit -m "feat: tambah CRUD transaksi SQLite"
```

### 12.3 Pull Request

Setiap perubahan yang akan digabungkan ke `main` harus melalui Pull Request.

Ketentuan:
1. Branch dibuat berdasarkan branch `main` yang telah disinkronkan.
2. Pull Request harus fokus pada perubahan yang jelas.
3. Minimal satu anggota lain melakukan review.
4. `flutter analyze` harus bersih tanpa error.
5. Aplikasi harus dapat berjalan sesuai perubahan yang diajukan.
6. Branch dihapus setelah merge apabila sudah tidak diperlukan.

### 12.4 Perlindungan Branch Main

Branch `main` merupakan branch utama proyek dan harus dilindungi.

Perubahan tidak dilakukan dengan push langsung ke `main`. Penggabungan dilakukan melalui Pull Request yang telah mendapatkan persetujuan.

### 12.5 Pencegahan Konflik

File yang memerlukan koordinasi sebelum perubahan:

- `pubspec.yaml`
- `lib/main.dart`
- Routing dan navigasi.
- Konfigurasi Firebase.

Setiap anggota wajib menginformasikan perubahan terhadap file bersama sebelum mengerjakannya.

### 12.6 Repository Proyek

Repository utama:

https://github.com/GSsolo/DompetMahasiswa

Branch fitur Fajar:

```text
feat/sqlite-crud-fajar
```

Penggabungan branch dan status Pull Request mengikuti keputusan Project Coordinator serta hasil review tim.

---

## 13. Status Pengembangan dan Pekerjaan Berikutnya

### 13.1 Status Fondasi Fajar

Pekerjaan fondasi storage dan logic Fajar telah melalui rangkaian commit dan pemeriksaan lokal.

| Area | Hasil |
|---|---|
| Model transaksi, kategori, dan anggaran | Implementasi fondasi tersedia |
| Database SQLite dan seed kategori | Implementasi tersedia dan diuji |
| SharedPreferences | Pembungkus AppPrefs tersedia |
| TransactionRepository | CRUD dan pencarian tersedia |
| BudgetRepository | Operasi kategori dan anggaran tersedia |
| Finance Calculator | Kalkulasi dan laporan tersedia |
| Formatter dan konstanta | Fondasi utility tersedia |
| Unit test dan database test | 31 pengujian lulus |
| Flutter Analyze | Bersih |
| APK Debug | Berhasil dibuat |
| Integrasi UI dengan seluruh fitur | Masih berlangsung |
| Integrasi REST API dan Firestore | Perlu verifikasi hasil implementasi Efraim |
| Demonstrasi final aplikasi | Belum selesai |

### 13.2 Status Pengembangan Tim

| Bagian | Penanggung Jawab | Status |
|---|---|---|
| Fondasi penyimpanan dan logika keuangan | Fajar | Telah diuji secara lokal |
| UI dan navigasi 10 layar | Putra | Perlu verifikasi integrasi |
| REST API kurs | Efraim | Perlu verifikasi implementasi |
| REST CRUD tagihan | Efraim | Perlu verifikasi implementasi |
| Backup dan restore Firestore | Efraim | Perlu verifikasi implementasi |
| Target tabungan cloud | Efraim | Perlu verifikasi implementasi |
| Integrasi seluruh fitur | Semua anggota | Belum selesai |
| Pengujian 10 skenario akhir | Semua anggota | Belum selesai |
| APK release | Semua anggota | Belum terverifikasi |
| Screenshot aplikasi final | Putra dan semua anggota | Menunggu UI terintegrasi |
| Video demonstrasi | Semua anggota | Belum tersedia |

### 13.3 Pekerjaan Berikutnya

Prioritas pengembangan selanjutnya:

1. Melanjutkan integrasi antarmuka Putra dengan repository Fajar.
2. Menyelesaikan integrasi REST API dan Firestore oleh Efraim.
3. Memastikan kontrak model dan repository sesuai keputusan teknis v1.1.
4. Mengintegrasikan navigasi melalui `main.dart` dan memastikan onboarding serta dashboard berjalan.
5. Menguji transaksi, anggaran, laporan, kurs, tagihan, backup, restore, dan pencarian secara end-to-end.
6. Memastikan data dan preferensi bertahan setelah aplikasi ditutup dan dibuka kembali.
7. Menguji aplikasi pada emulator dan perangkat Android nyata.
8. Memperbarui widget test agar menguji antarmuka DompetMahasiswa.
9. Mengambil screenshot dari aplikasi yang sudah terintegrasi.
10. Membuat APK release dan video demonstrasi.
11. Melengkapi dokumentasi kontribusi serta memastikan seluruh Pull Request telah direview dan digabungkan.

---

## 14. Dokumentasi Visual Aplikasi

Screenshot final harus diambil dari aplikasi DompetMahasiswa yang sudah terintegrasi, bukan dari Flutter Demo Home Page atau tampilan sementara.

Dokumentasi visual yang perlu disiapkan:

| No. | Tampilan | Keterangan |
|---:|---|---|
| 1 | Onboarding | Halaman sambutan dan pengisian profil |
| 2 | Dashboard | Saldo dan ringkasan keuangan |
| 3 | Tambah Transaksi | Formulir pencatatan transaksi |
| 4 | Riwayat Transaksi | Daftar transaksi dan pencarian |
| 5 | Anggaran | Pengaturan dan pemantauan anggaran |
| 6 | Konversi Kurs | Kurs referensi harian terbaru |
| 7 | Laporan Bulanan | Ringkasan dan visualisasi laporan |
| 8 | Tagihan | Daftar dan pengelolaan tagihan |
| 9 | Target Tabungan dan Cloud | Target tabungan, backup, dan restore |
| 10 | Pengaturan | Tema dan informasi aplikasi |

Screenshot dimasukkan ke README setelah tampilan final tersedia agar dokumentasi benar-benar menggambarkan aplikasi yang dapat dijalankan.

---

## 15. Referensi dan Dokumen Proyek

Pengembangan DompetMahasiswa mengacu pada dokumen berikut:

1. **DompetMahasiswa — Dokumen Rancangan Proyek v1.0**  
   Dokumen awal yang menjelaskan latar belakang, tujuan, fitur, arsitektur, teknologi, dan rancangan pengembangan aplikasi.

2. **DompetMahasiswa — Rencana Pembagian Kerja Tim v1.0**  
   Dokumen pembagian tugas, tanggung jawab anggota, tahapan pengembangan, pengujian, dan kolaborasi GitHub.

3. **Keputusan Final Teknis Data dan Integrasi v1.1**  
   Dokumen keputusan teknis final yang disahkan pada 1 Desember 2026 dan menjadi sumber kebenaran tunggal untuk kontrak model, database, API, Firestore, serta aturan integrasi.

4. **Dokumentasi Progres, Keputusan, dan Panduan Lanjutan DompetMahasiswa v1.0**  
   Dokumen yang mencatat progres pengembangan, riwayat pekerjaan, keputusan teknis, status proyek, serta panduan kelanjutan pekerjaan setiap anggota.

### 15.1 Prinsip Konsistensi Dokumentasi

Apabila terdapat perbedaan antara dokumen rancangan awal, rencana pembagian kerja, dan keputusan teknis final, maka **Keputusan Final Teknis Data dan Integrasi v1.1** menjadi acuan utama.

Status pekerjaan hanya dinyatakan selesai apabila didukung oleh implementasi, commit, hasil pengujian, atau demonstrasi yang dapat diverifikasi.

---

## 16. Penutup

DompetMahasiswa dikembangkan sebagai aplikasi pengelolaan keuangan mahasiswa yang menggabungkan pencatatan transaksi, pengaturan anggaran, laporan keuangan, konversi mata uang, pengelolaan tagihan, serta pencadangan data berbasis cloud.

Melalui pembagian tanggung jawab berdasarkan lapisan arsitektur, proyek ini menerapkan pengembangan perangkat lunak secara kolaboratif dengan Flutter dan Dart.

Pengembangan dilakukan secara bertahap dengan memperhatikan konsistensi kontrak data, pemisahan tanggung jawab, pengujian, dan dokumentasi agar aplikasi dapat dikembangkan serta dipelihara dengan baik.

**DompetMahasiswa — Catat, pahami, dan atur uang bulananmu.**