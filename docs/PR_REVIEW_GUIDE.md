# Pull Request Review Guide — DompetMahasiswa

Panduan ini digunakan oleh reviewer manusia dan AI reviewer untuk menilai PR sebelum merge ke `main`.

## 1. Tujuan review

Memastikan setiap PR:
- Sesuai dengan tujuan dan deskripsi PR.
- Mematuhi keputusan teknis final dan ruang lingkup proyek.
- Tidak merusak fitur atau kontrak modul lain.
- Menghormati kepemilikan file dan pembagian kerja.
- Memiliki bukti pengujian yang relevan.
- Layak diintegrasikan dengan risiko yang dipahami.

Review bukan sekadar pemeriksaan sintaks atau gaya penulisan.

## 2. Sebelum mulai review

- [ ] Pastikan PR berasal dari branch yang benar.
- [ ] Pastikan base branch benar (`main` atau branch dependensi yang memang disepakati).
- [ ] Periksa judul dan deskripsi PR.
- [ ] Periksa daftar commit dan seluruh file pada tab **Files changed**.
- [ ] Pastikan tidak ada file generated, konfigurasi lokal, secret, atau perubahan tak relevan.
- [ ] Periksa apakah PR bergantung pada PR/branch lain.
- [ ] Periksa apakah perubahan menyentuh file lintas kepemilikan atau file bersama.
- [ ] Baca keputusan teknis yang relevan di `docs/technical-decisions.md`.

## 3. Area pemeriksaan

### A. Bug dan runtime
- Null safety dan nilai kosong.
- Validasi input dan batas minimum/maksimum.
- Async/await, timeout, lifecycle, dan mounted state.
- Penanganan exception dan HTTP status.
- Parsing JSON dan tipe data yang tidak sesuai.
- Kondisi offline, data cache, dan retry.
- Edge cases dan alur yang tidak normal.

### B. Validasi logic dan kontrak data
- Field, tipe, nama key, format tanggal, dan satuan.
- `amount` versus `amountBase`.
- Base currency IDR.
- Agregasi laporan/saldo memakai `amountBase`.
- Kontrak model, service, repository, dan UI.
- Konsistensi SQLite, SharedPreferences, REST, dan Firestore.

### C. Konsistensi deskripsi PR
- Apakah semua fitur yang diklaim benar-benar ada?
- Apakah ada bagian yang belum selesai?
- Apakah ada file/perubahan yang tidak dijelaskan?
- Apakah dokumentasi dan screenshot sesuai implementasi?

### D. Dampak dan regression
- Apakah perubahan memengaruhi modul lain?
- Apakah signature atau serialization contract berubah?
- Apakah database migration diperlukan?
- Apakah routing atau startup flow berubah?
- Apakah cache/preferences lama tetap kompatibel?
- Apakah perubahan menambah dependency atau mengubah konfigurasi build?

### E. Kualitas kode
- Penamaan, readability, struktur, dan duplikasi.
- Pemisahan Presentation/Logic/Data.
- Konsistensi dengan pola proyek.
- Error message ramah pengguna.
- Test yang relevan dan assertion bermakna.
- Responsivitas, empty/loading/error states untuk UI.

### F. Keamanan dan data integrity
- Tidak ada secret/private key dalam repository.
- Firestore Rules tidak terbuka.
- Operasi destruktif memerlukan konfirmasi.
- Restore mengganti data hanya setelah validasi dan konfirmasi.
- Penggantian transaksi restore atomik.
- Recovery code diperlakukan sebagai bearer credential.
- Dokumen Firestore tidak melampaui batas ukuran.

## 4. Severity

| Tingkat | Arti | Tindakan |
|---|---|---|
| Blocker/Critical | Data loss, akses tidak sah, crash utama, atau pelanggaran keputusan inti | Wajib diperbaiki sebelum merge |
| Major | Bug penting, regression, kontrak rusak, atau fitur utama tidak bekerja | Umumnya wajib diperbaiki sebelum merge |
| Minor | Masalah terbatas dengan dampak rendah | Perbaiki atau catat tindak lanjut |
| Suggestion | Peningkatan opsional, bukan bug | Tidak menghalangi merge |
| Needs verification | Bukti belum cukup untuk menyimpulkan | Minta bukti/tes tambahan |

Temuan harus menyebut file/baris, bukti, dampak, dan rekomendasi. Jangan menaikkan severity tanpa alasan.

## 5. Validasi teknis

Jalankan sesuai cakupan PR dan lingkungan yang tersedia:

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

Tambahkan test terarah untuk modul yang berubah. Catat:
- Perintah yang benar-benar dijalankan.
- Hasil aktual.
- Test yang dilewati dan alasannya.
- Skenario manual yang dilakukan.
- Batasan yang belum diverifikasi.

Jangan menyatakan “semua test lulus” jika hanya menjalankan test subset.

## 6. Checklist khusus per area

### UI / Presentation (Putra)
- [ ] Sesuai desain dan alur fitur.
- [ ] Loading, success, empty, dan error state sesuai kebutuhan.
- [ ] Input divalidasi.
- [ ] Navigasi tidak buntu.
- [ ] Dialog konfirmasi muncul untuk operasi destruktif.
- [ ] Layout responsif dan tidak overflow.
- [ ] UI tidak mengakses database/API secara langsung jika seharusnya melalui repository/service.

### SQLite / Logic (Fajar)
- [ ] Query menggunakan parameter, bukan interpolasi input mentah.
- [ ] Foreign key dan constraint tetap berlaku.
- [ ] CRUD dan sorting sesuai kontrak.
- [ ] Kalkulasi memakai `amountBase` untuk nilai agregat.
- [ ] Query bulan menggunakan format yang disepakati.
- [ ] Perubahan schema memiliki migration/upgrade plan.
- [ ] Restore replacement tetap atomik.

### REST / Currency / Cloud (Efraim)
- [ ] Timeout 10 detik dan status HTTP ditangani.
- [ ] JSON mapping sesuai respons aktual.
- [ ] API error tidak menyebabkan crash.
- [ ] Kurs ditampilkan sebagai referensi harian beserta tanggal.
- [ ] Cache offline ditandai dengan jelas.
- [ ] Bill CRUD memakai endpoint dan payload yang diverifikasi.
- [ ] Firestore Rules diuji dan tidak terbuka.
- [ ] Backup bulanan, schema version, base currency, dan recovery code divalidasi.
- [ ] Restore melalui konfirmasi dan penggantian lokal atomik.
- [ ] Savings-goal contract sudah disepakati.

## 7. PR description template

Gunakan template berikut pada PR:

```markdown
## Ringkasan
Jelaskan tujuan PR dan masalah yang diselesaikan.

## Ruang Lingkup
- [ ] Fitur/komponen yang diubah
- [ ] File penting yang berubah

## Detail Implementasi
Jelaskan perubahan utama dan keputusan teknis terkait.

## Dependensi dan Dampak
- Dependensi PR lain:
- Kontrak yang berubah:
- Dampak terhadap modul lain:
- File bersama yang disentuh:

## Cara Pengujian
Tuliskan langkah reproduksi dan skenario manual.

## Hasil Pengujian
- [ ] flutter analyze
- [ ] flutter test
- [ ] flutter build apk --debug (jika relevan)
- [ ] Pengujian manual

Tempelkan hasil aktual, bukan hanya checklist.

## Bukti
Screenshot, video, contoh request/response, atau log yang relevan.

## Risiko dan Catatan
Tuliskan hal yang belum diverifikasi atau risiko yang diketahui.
```

## 8. Prompt AI review untuk GitHub Copilot

Gunakan prompt ini pada halaman PR. Pastikan `docs/technical-decisions.md`, `docs/PROJECT_CONTEXT.md`, dan `.github/copilot-instructions.md` sudah tersedia pada branch/repository yang dapat diakses Copilot.

```text
Lakukan analisis dan code review secara menyeluruh terhadap Pull Request (PR) ini.

Bertindaklah sebagai Senior Software Engineer dan Code Reviewer yang berpengalaman dalam mengevaluasi kualitas kode, konsistensi implementasi, serta kesesuaian perubahan kode dengan tujuan dan deskripsi PR.

Sebelum menilai kode:
1. Baca instruksi repository pada .github/copilot-instructions.md.
2. Baca konteks proyek pada docs/PROJECT_CONTEXT.md dan keputusan teknis pada docs/technical-decisions.md jika file tersedia dalam konteks repository.
3. Periksa base branch, deskripsi PR, commit, dan seluruh diff.
4. Baca file terkait di luar diff jika diperlukan untuk memahami kontrak dan dampak perubahan.
5. Jangan menganggap konteks yang tidak dapat diakses sudah diketahui.

Fokus review:

1. Bug & Error Detection
Identifikasi bug, kesalahan logika, runtime error, edge cases, async/lifecycle issue, dan masalah yang dapat membuat fitur gagal.

2. Code & Logic Validation
Periksa ketepatan implementasi, business rules, model, tipe data, serialisasi, API contract, persistence, dan konsistensi arsitektur.

3. PR Description Consistency
Bandingkan klaim deskripsi PR dengan perubahan aktual. Tandai implementasi yang belum ada, perubahan tak relevan, atau dokumentasi yang tidak sesuai.

4. Impact & Regression Analysis
Periksa dampak terhadap fitur, modul, file bersama, database, preferences, API, navigasi, dan kontrak anggota lain.

5. Code Quality & Best Practices
Periksa readability, maintainability, naming, duplication, separation of concerns, dan konsistensi dengan pola proyek yang sudah digunakan.

6. Project Decision & Ownership Compliance
Periksa kesesuaian terhadap keputusan teknis final DompetMahasiswa dan pembagian kepemilikan file. Jangan rekomendasikan perubahan sepihak pada file anggota lain tanpa menyebut kebutuhan koordinasi.

Format hasil:

- Overall Assessment: ringkasan kualitas, kesesuaian, dan kesiapan merge.
- Identified Issues: setiap temuan menyertakan severity, file/baris, bukti kode, dampak, dan rekomendasi.
- PR Description Validation: klaim yang sesuai, tidak sesuai, belum diterapkan, atau tidak relevan.
- Potential Risks: risiko regression, data integrity, security, offline, dan kompatibilitas.
- Recommendations: tindakan konkret dan prioritasnya.
- Verification Gaps: hal yang belum dapat dipastikan dan bukti tambahan yang dibutuhkan.

Ketentuan:
- Review harus kritis, objektif, dan berdasarkan bukti dari repository.
- Jangan hanya memeriksa sintaks atau compile.
- Jangan mengada-ada bug atau persyaratan.
- Bedakan confirmed defect, potential risk, suggestion, dan needs verification.
- Jangan mengubah kode.
- Jangan mengklaim test/analyze/build sudah lulus jika tidak menjalankannya atau tidak memiliki hasilnya.
- Jika tidak dapat membaca dokumen atau file tertentu, nyatakan keterbatasan tersebut.
- Jangan menyetujui PR hanya berdasarkan deskripsi atau hasil AI review.

Tujuan akhir:
Membantu reviewer manusia memastikan PR sesuai kebutuhan, keputusan teknis, kontrak integrasi, dan aman untuk dipertimbangkan merge setelah verifikasi.
```

## 9. Reviewer decision checklist

Sebelum approval:
- [ ] Tidak ada Blocker/Critical yang belum ditangani.
- [ ] Tidak ada Major yang belum ditangani atau diterima secara eksplisit.
- [ ] Deskripsi PR sesuai dengan diff.
- [ ] Kontrak dan kepemilikan file terjaga.
- [ ] Hasil analyze/test tersedia dan sesuai cakupan.
- [ ] Aplikasi berjalan untuk perubahan yang relevan.
- [ ] Dampak lintas modul dipahami.
- [ ] Minimal satu reviewer anggota tim memberikan review.
- [ ] Merge target dan urutan dependensi benar.

**Approval berarti reviewer menerima perubahan berdasarkan bukti yang tersedia; bukan jaminan bahwa tidak mungkin ada bug.**
