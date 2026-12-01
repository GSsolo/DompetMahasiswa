# DompetMahasiswa — Project Context and Technical Reference

**Dokumen pendamping repository**  
**Basis keputusan teknis:** Keputusan Final Teknis Data dan Integrasi v1.1 — FINAL & DISAHKAN TIM, 1 Desember 2026.  
**Tujuan:** menyediakan konteks proyek yang ringkas dan konsisten bagi anggota tim, reviewer manusia, dan AI code reviewer.

> **Aturan otoritas:** dokumen ini merangkum keputusan yang telah disahkan. Jika ada perbedaan, ikuti `Keputusan Final Teknis Data dan Integrasi v1.1` sebagai sumber kebenaran teknis. Dokumen rancangan v1.0 adalah dokumen ruang lingkup awal dan harus dibaca dengan koreksi/keputusan final v1.1.

## 1. Identitas dan tujuan

- **Nama:** DompetMahasiswa
- **Tagline:** Catat, pahami, dan atur uang bulananmu.
- **Platform:** aplikasi mobile Flutter dan Dart, target utama Android.
- **Konteks akademik:** Mata Kuliah Pemrograman Mobile, Departemen Teknik Informatika, Universitas Hasanuddin.
- **Pengguna sasaran:** mahasiswa yang ingin mencatat pemasukan/pengeluaran, mengelola anggaran, dan memahami kondisi keuangan bulanannya.
- **Tujuan:** aplikasi yang stabil, mudah digunakan, terdokumentasi, menerapkan materi perkuliahan, dan layak menjadi portofolio GitHub.

## 2. Ruang lingkup

### In scope
- Pencatatan transaksi pemasukan dan pengeluaran.
- Kategori transaksi.
- Anggaran bulanan per kategori.
- Konversi kurs.
- Laporan bulanan.
- Pengaturan dan tema.
- Pencarian/filter transaksi.
- Pengingat tagihan melalui REST API.
- Backup/restore cloud.
- Target tabungan.

### Out of scope untuk MVP
- Integrasi rekening bank atau dompet digital.
- Pembayaran.
- Autentikasi multi-akun.
- Publikasi ke Play Store/App Store.
- Build iOS yang memerlukan macOS dan Xcode.

## 3. Feature catalogue and ownership

| ID | Fitur | Prioritas | PIC utama | Catatan |
|---|---|---|---|---|
| F01 | Onboarding dan profil | Must | Putra | Nama pengguna dan status onboarding |
| F02 | Dashboard | Must | Putra | Saldo, ringkasan pemasukan/pengeluaran, transaksi terbaru |
| F03 | Catat transaksi SQLite CRUD | Must | Fajar | Tambah, lihat, ubah, hapus |
| F04 | Kategori dan anggaran bulanan | Must | Fajar | Kategori bawaan dan batas anggaran |
| F05 | Konversi kurs | Must | Efraim | Frankfurter API, cache, loading/success/error |
| F06 | Laporan bulanan | Must | Fajar | Ringkasan dan rincian per kategori |
| F07 | Cadangan cloud dan target tabungan | Should | Efraim | Firestore backup/restore dan savings goals |
| F08 | Pengingat tagihan REST CRUD | Should | Efraim | mockapi.io GET/POST/PUT/DELETE |
| F09 | Pengaturan dan Tentang | Must | Putra | Tema, informasi aplikasi; base currency tetap IDR |
| F10 | Pencarian dan filter | Should | Putra (UI), Fajar (query/logic) | UI search/filter di history; query SQLite di repository |

Prioritas Must/Should/Could adalah prioritas MVP yang ditetapkan dokumen rancangan, dengan koreksi pembagian peran dan keputusan teknis final.

## 4. Struktur tim, kepemilikan, dan tanggung jawab

### Putra — UI/UX & Presentation Lead
- PIC F01, F02, F09, dan bagian UI F10.
- Memiliki `lib/screens/`, `lib/widgets/`, `lib/theme/`, dan aset UI.
- Membangun layar, navigasi, reusable widgets, tema Material 3, responsivitas, dialog, dan tampilan state.

### Efraim — Data & Integration Lead; Project Coordinator
- PIC F05, F07, F08.
- Memiliki `lib/models/rate.dart`, `bill.dart`, `api_exception.dart`, folder `lib/services/`, Firestore Rules, serta integrasi Firebase.
- Menyusun dokumentasi API/Firestore.
- Mengelola repository workflow, GitHub Issues, jadwal sinkronisasi, koordinasi review, dan merge akhir PR ke `main`.

### Fajar — Storage & Logic Lead
- PIC F03, F04, F06, dan bagian query/logic F10.
- Memiliki `lib/database/`, `lib/repositories/`, dan `lib/utils/`.
- Mengelola SQLite, SharedPreferences melalui `AppPrefs`, repository, kalkulasi keuangan, formatter, dan query pencarian.

### File dan area yang membutuhkan koordinasi
- `lib/main.dart`, routing/navigasi, `pubspec.yaml`, `pubspec.lock`, Firebase configuration, dan shell bersama.
- Perubahan `TransactionModel`/serialisasi wajib melibatkan review Fajar dan Efraim.
- Perubahan key/wrapper `AppPrefs` wajib dikoordinasikan dengan Fajar dan konsumen terkait.
- Jangan mengubah file milik anggota lain tanpa persetujuan pemilik dan koordinasi tim.

## 5. Architecture and technology

Arsitektur tiga lapisan:

1. **Presentation:** `screens`, `widgets`, `theme`.
2. **Logic:** `repositories`, `utils`.
3. **Data:** `services`, SQLite, SharedPreferences, REST API, Firestore.

Pola state yang disepakati untuk konteks materi kuliah:
- `setState()` untuk state lokal UI.
- `FutureBuilder` untuk operasi asynchronous dan state Loading/Success/Error.

Teknologi/paket yang tercantum dalam rancangan:
- Flutter/Dart.
- `http` untuk HTTP/REST.
- `sqflite` dan `path` untuk SQLite.
- `shared_preferences` untuk key-value lokal.
- `firebase_core` dan `cloud_firestore` untuk cloud.
- `intl` untuk format angka/tanggal.
- `fl_chart` opsional; grafik sederhana dapat dibuat dengan widget dasar.

Jangan menambah framework state management atau arsitektur baru tanpa alasan dan persetujuan tim.

## 6. Final technical decisions

### K-02 — API kurs dan mock API
- Ditetapkan pada Fase 0.
- Kurs: Frankfurter API, host yang disahkan `api.frankfurter.app`.
- Mock API tagihan: mockapi.io.
- Label UI wajib **“kurs referensi harian terbaru”**, bukan “kurs real-time”, dan menampilkan tanggal referensi.
- Jangan mengganti host API tanpa verifikasi dan keputusan tim yang terdokumentasi.

### K-03/K-04/K-05/K-06 — Model transaksi, amountBase, base currency, rounding
- Nama model: `TransactionModel`, file `lib/models/transaction_model.dart`.
- Mata uang dasar MVP dikunci `IDR`.
- `amount` menyimpan nominal asli dalam mata uang transaksi.
- `amountBase` menyimpan ekuivalen IDR bulat, SQLite `amount_base INTEGER NOT NULL CHECK (amount_base > 0)`.
- Semua saldo, anggaran, dan laporan harus menggunakan `amountBase`, bukan menjumlahkan `amount` lintas mata uang.
- Rumus: `amountBase = (amount * rate).round()`; transaksi IDR menggunakan pembulatan nominal IDR.
- Hasil konversi wajib minimal Rp1. Jika hasil pembulatan kurang dari 1, tolak dengan pesan: **“Nominal terlalu kecil setelah dikonversi ke IDR”**.

### K-07 — SharedPreferences
Tujuh key resmi:

| Key | Tipe | Default | Fungsi |
|---|---|---|---|
| `onboarded` | bool | `false` | Status onboarding |
| `user_name` | String | `''` | Nama pengguna |
| `base_currency` | String | `'IDR'` | Mata uang dasar yang dikunci |
| `dark_mode` | bool | `false` | Preferensi tema |
| `last_pair` | String | `''` | Pasangan kurs terakhir, contoh `USD-IDR` |
| `last_rate_json` | String | `''` | Cache objek Rate untuk offline |
| `backup_code` | String | `''` | Kode pemulihan 12 karakter |

Semua akses SharedPreferences melalui `AppPrefs`.

### K-09 — Integrasi FutureBuilder dengan pola shell + PR
- Putra membuat kerangka UI: `rate_screen.dart`, `bills_screen.dart`, `savings_cloud_screen.dart`, serta `state_views.dart`.
- Efraim menambahkan `FutureBuilder` dan pemanggilan service melalui PR kecil.
- Tujuannya menjaga kepemilikan folder sekaligus memenuhi materi Modul 6.

### K-11/K-12/K-13 — Firestore, restore, savings goals
Struktur konseptual:
```text
backups/{code}
  metadata:
    schema_version: 1
    base_currency: "IDR"
    backed_up_at
    transaction_count
    months
  months/{yyyy-MM}
  savings_goals/{id}
```
- Backup transaksi dikelompokkan per bulan.
- Restore memvalidasi format kode, `schema_version == 1`, dan `base_currency == IDR`.
- Restore **mengganti seluruh transaksi lokal**, bukan merge.
- Sebelum restore wajib ada konfirmasi `showCupertinoDialog`.
- Penggantian transaksi lokal dilakukan atomik melalui `TransactionRepository.replaceAllTransactions()` dalam satu transaksi SQLite.
- Target tabungan dan setoran dimasukkan manual melalui UI.

### K-14 — Firebase client configuration
- `google-services.json` dan `firebase_options.dart` di-commit sesuai keputusan final, dengan syarat Firestore Rules sudah dikunci sebelum PR Firebase pertama di-merge.
- Client configuration bukan pengganti Firestore Security Rules.
- Jangan pernah menyertakan private service-account key atau credential server rahasia.

### K-16/K-17 — Layar, navigasi, dan obscureText
- Terdapat 10 file layar resmi:
  `onboarding_screen.dart`, `home_screen.dart`, `add_transaction_screen.dart`, `history_screen.dart`, `budget_screen.dart`, `rate_screen.dart`, `report_screen.dart`, `bills_screen.dart`, `savings_cloud_screen.dart`, `settings_screen.dart`.
- Navigasi utama menggunakan `Drawer`; `FloatingActionButton` pada `HomeScreen` membuka `AddTransactionScreen`.
- `TextField(obscureText: true)` digunakan untuk input kode pemulihan cloud dengan kontrol tampil/sembunyikan.

## 7. Data contracts

### TransactionModel
Fields:
- `int? id`
- `String type` — `income` atau `expense`
- `double amount`
- `String currency` — ISO 4217 3-letter code
- `int amountBase` — IDR integer
- `int categoryId`
- `String note` — default empty
- `String date` — `yyyy-MM-dd`

Methods:
- `toMap()`
- `TransactionModel.fromMap(Map<String, dynamic>)`

Serialization keys: `id`, `type`, `amount`, `currency`, `amount_base`, `category_id`, `note`, `date`.

### Category
- `int? id`, `String name`, `String icon`, `String type`.
- IDs 1–8 expense: Makan, Transportasi, Kuliah, Hiburan, Belanja, Kesehatan, Tagihan, Lainnya.
- IDs 9–12 income: Uang Saku, Kerja Paruh Waktu, Beasiswa, Lainnya.
- Default IDs are permanent; do not casually change them.

### Budget
- `int? id`, `int categoryId`, `String month` (`yyyy-MM`), `int limitAmount` (positive IDR integer).

### Rate
- `String from`, `String to`, `double rate`, `String date` (`yyyy-MM-dd`), `String fetchedAt` (ISO-8601).
- `convertToBase(double amount)`, `fromJson`, `toJson`.

### Bill
- `String id` (provided by mockapi.io), `String title`, `int amount` (IDR), `String dueDate` (`yyyy-MM-dd`), `bool isPaid`, `String note`.
- JSON uses `due_date` and `is_paid` for corresponding fields; model exposes `fromJson` and `toJson`.

### ApiException
- `String message` — user-friendly Indonesian message.
- `int? statusCode` — HTTP status or null for network/timeout conditions.

## 8. Service and repository contracts

### ExchangeRateService — F05
- `Future<Rate> fetchRate({required String from, required String to})`
- `Rate? getCachedRate()`
- HTTP GET, timeout 10 seconds.
- HTTP 200: parse response, persist JSON via `AppPrefs.setLastRateJson()`, persist pair via `AppPrefs.setLastPair()`.
- 4xx: user-appropriate `ApiException`.
- 5xx: service error message, including “Server kurs sedang bermasalah, silakan coba beberapa saat lagi”.
- `SocketException`/`TimeoutException`: map to user-friendly offline error.
- UI offers retry and cached-rate use when cache exists.

### BillService — F08
- Base resource: mockapi.io `/bills`; project-specific URL must be supplied/configured, never invented.
- `getBills()` GET, success 200.
- `createBill(Bill)` POST, success 200 or 201.
- `updateBill(Bill)` PUT, success 200.
- `deleteBill(id)` DELETE, success 200 or 204.
- Timeout 10 seconds.
- Explicit status and network error handling.

### FirestoreService — F07
- `generateOrGetBackupCode()`: secure 12-character code using `Random.secure()` and alphabet `ABCDEFGHJKLMNPQRSTUVWXYZ23456789`.
- `backupAllData(List<TransactionModel>)`: group by `date.substring(0, 7)`, write monthly docs in `WriteBatch`, then update parent metadata.
- `fetchBackupForRestore(inputCode)`: validate code/schema/base currency, collect monthly transactions.
- Save restored transactions through `TransactionRepository.replaceAllTransactions()`.
- Savings goal methods include retrieval, creation, deposit addition, and deletion. Exact savings-goal field contract must be agreed/documented before integration.

### Repositories — Fajar
`TransactionRepository`:
- `insertTransaction`
- `updateTransaction`
- `deleteTransaction`
- `getAllTransactions` sorted `date DESC, id DESC`
- `getRecentTransactions`
- `getTransactionsByMonth`
- `searchTransactions` with optional keyword/category/type/date range
- `replaceAllTransactions` atomically

`BudgetRepository`:
- `getCategories`
- `getBudgetsByMonth`
- `upsertBudget` by unique category/month
- `deleteBudget`

Check actual current method signatures before relying on this reference; report any implementation drift rather than assuming.

## 9. Security and data integrity notes

Approved Firestore Rules requirements:
- No unrestricted `allow read, write: if true`.
- Listing the parent `backups` collection is prohibited.
- Validate backup code document IDs against the approved 12-character pattern and month IDs against `yyyy-MM`.
- Ensure code generator and rules regex are consistent. The approved generator alphabet excludes `I` and `O`; regex should be reviewed for exact alignment before release.
- Recovery code is a bearer credential, not account authentication.
- Check monthly document size against Firestore's 1 MiB document limit. Split/adjust payload only through a documented team decision.
- Verify `replaceAllTransactions()` rollback/atomic behavior through tests before relying on restore.

These are review requirements and risks to validate, not permission to silently redesign the system.

## 10. Team dependencies and hand-offs

| Work item | Can proceed independently | Depends on |
|---|---|---|
| F05 models/service | API contract agreed | AppPrefs cache wrapper for integration; rate screen/state widgets for UI |
| F05 UI integration | UI shell and service contracts | Putra's `rate_screen.dart`, `state_views.dart`; Fajar's AppPrefs |
| F08 BillService | endpoint/JSON contract verified | Putra's `bills_screen.dart` for UI integration |
| F07 Firestore service/rules | cloud schema and security contract agreed | Fajar's TransactionModel/repository; Putra's savings/cloud screen and dialogs |
| FutureBuilder integration | method signatures and states known | shell screens and state views from Putra; services from Efraim |

Handoffs should state:
1. What file/method/component is needed.
2. Exact contract: signature, fields, types, JSON, expected behavior.
3. When it is needed and what is blocked.
4. Evidence: branch, commit/PR, test/analyze output, screenshot or demo.

## 11. Integration gates

| Gate | Minimum evidence | Meaning |
|---|---|---|
| G1 — Contract agreed | Method signatures, fields, JSON keys, types, error behavior, ownership | Team agrees how components communicate |
| G2 — Component available | File/branch, dependencies, clean analyze, relevant unit tests | Component can be integrated |
| G3 — Component usable | Example invocation, input/output, error cases documented | Consumer can call it correctly |
| G4 — PR integration | Focused PR, ownership respected, one approval, tests/analyze | Integration changes reviewed |
| G5 — Feature validated | Relevant scenarios including offline/error/destructive flows | Feature may be called integrated/validated |
| G6 — Release ready | Project scenarios, debug/release build, docs, README, APK/demo | Ready for final delivery |

A model/service existing is not equivalent to a complete feature. Distinguish logic complete, UI complete, integrated, and validated.

## 12. Git workflow and PR policy

- Branch naming: `feat/<feature>-<name>`, lowercase.
- Feature branches originate from `main`, unless an explicitly documented dependent/stacked PR is used.
- `main` is protected; merge through PR.
- At least one approval from another member.
- `flutter analyze` must be clean; application must run normally.
- Announce changes to shared files (`pubspec.yaml`, `pubspec.lock`, `lib/main.dart`, routing, Firebase configuration, shared shell) before work begins.
- Keep PRs focused; include purpose, scope, changed files, tests and results, screenshots/demo where relevant, dependencies, and impact.
- Do not reset/rebase/merge/force-push a problematic branch before graph audit, backup, and team agreement.

## 13. Review and validation expectations

Review each PR against:
- Actual diff and PR description.
- Approved project decisions and feature scope.
- Layer boundaries and ownership.
- Data model, JSON mapping, persistence and business rules.
- Error handling, loading/empty/success states, offline behavior.
- Regression/cross-module impact.
- Tests and reproducibility.
- Security and destructive operations where applicable.

Typical checks (run only when applicable and report actual outputs):
```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

Manual checks should cover the changed feature, relevant navigation, empty/error states, offline/API failure, and destructive confirmation/restore when applicable.

## 14. Known items that require verification, not assumptions

- Actual Frankfurter response parsing and endpoint behavior must be tested; do not assume provider payload.
- The final technical decision names `api.frankfurter.app`; any host change requires team review.
- Actual mockapi.io project URL and resource response shape must be verified; do not fabricate them.
- Savings-goal field schema and deposit behavior need an explicit contract.
- Firestore Rules must align precisely with code generation and access model.
- Firestore monthly documents must remain below the document-size limit.
- Restore replacement must be tested for rollback and data integrity.
- Current branch/PR status, test results, and files must be checked at review time; historical progress notes are not current proof.
