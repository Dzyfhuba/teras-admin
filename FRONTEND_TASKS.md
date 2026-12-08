# Pembagian Task Frontend Flutter

Dokumen ini membagi pekerjaan frontend dengan ID, urutan, judul, dan kontributor yang sama dengan pembagian backend. Setiap task UI memiliki satu file page/widget di feature masing-masing; kerjakan UI hanya di file yang ditetapkan. Jangan mengubah router, shell navigasi, API contract, atau model bersama. Integrasi antar-page dan routing ditangani pada task-14.

Model Flutter dikelompokkan di `lib/features/<feature>/data/models/` bersama feature terkait. Parser lintas feature ada di `lib/features/shared/data/parsers/`. Field relasi tetap berupa ID biasa; aplikasi tidak mengasumsikan adanya constrained foreign key di database. `openapi.yaml` adalah kontrak yang diinginkan Flutter dan menjadi acuan integrasi Swagger backend.

Komentar `BEGIN TASK ...` dan `END TASK ...` membatasi area kerja. Pertahankan kedua marker tersebut. Untuk file model atau kontrak bersama, kontributor task UI cukup membaca file dan tidak mengubahnya.

## Daftar task dan instruksi kerja

<!-- BEGIN TASK task-02-auth-response -->
### task-02-auth-response — Foundation Database, Autentikasi, Response, dan Middleware — M Ferdli, Muhammad Alyan

**Area kerja:** Database/migrasi backend, parser model bersama, model profil autentikasi, dan API lintas modul. Tidak ada page/widget UI.

**Instruksi:**
- Selaraskan kolom dan nama relasi database dengan model Flutter dan `openapi.yaml`, termasuk tipe, nullability, dan status.
- Pastikan migrasi pada database baru menghasilkan skema yang konsisten. Jangan menambahkan foreign key constraint.
- Terapkan autentikasi Sanctum dengan bearer token sesuai `openapi.yaml`.
- Samakan envelope response sukses `{message,data}`, pagination `{message,data,meta}`, dan validasi `{message,errors}` dengan kontrak.
- Pastikan status HTTP 401, 403, 404, dan 422 digunakan sesuai kondisi.
- Koordinasikan perubahan schema, parser/model Flutter, middleware, dan kontrak API dalam task ini sebelum task fitur bergantung padanya. Jangan mengubah page/widget fitur.
<!-- END TASK task-02-auth-response -->

<!-- BEGIN TASK task-03-academic-year -->
### task-03-academic-year — CRUD Tahun Ajaran — Muh Tegar R

**Page:** `lib/features/academic_years/presentation/pages/academic_years_page.dart`

**Instruksi:**
- Implementasikan daftar, pencarian, tambah, edit, aktivasi, dan penghapusan tahun ajaran pada file page yang ditetapkan.
- Gunakan model `AcademicYear` dan endpoint `/api/academic-years`; tampilkan state loading, kosong, dan error.
- Validasi tanggal dan minta konfirmasi sebelum menghapus. Jangan mengubah file lain.
<!-- END TASK task-03-academic-year -->

<!-- BEGIN TASK task-04-student-crud -->
### task-04-student-crud — CRUD Data Siswa — Ahmad Farrel

**Widget:** `lib/features/students/presentation/pages/student_data_page.dart`

**Instruksi:**
- Implementasikan daftar, pencarian, filter, detail, tambah, edit, dan penghapusan siswa pada page yang ditetapkan.
- Gunakan model `Student` serta pagination dan filter endpoint `/api/students`, termasuk tahun ajaran, rombel, dan status.
- Jangan implementasikan import Excel di task ini dan jangan mengubah file lain.
<!-- END TASK task-04-student-crud -->

<!-- BEGIN TASK task-05-student-excel-import -->
### task-05-student-excel-import — Import Excel Siswa — Muhammad Ilham R

**Widget:** `lib/features/students/presentation/widgets/import_students_dialog.dart`

**Instruksi:**
- Implementasikan pemilihan dan pengiriman file `.xlsx` ke `POST /api/students/import`.
- Tampilkan jumlah data imported, skipped, dan failed serta rincian error per baris dari response.
- Ikuti format sheet dan header pada kontrak API. Jangan mengubah widget CRUD siswa atau halaman template.
<!-- END TASK task-05-student-excel-import -->

<!-- BEGIN TASK task-06-excel-template -->
### task-06-excel-template — Template Import Excel — Azzahra Nabila

**Page:** `lib/features/students/presentation/pages/student_import_template_page.dart`

**Instruksi:**
- Sediakan aksi unduh template melalui `GET /api/students/import/template`.
- Tampilkan status proses dan pesan error, serta jelaskan format workbook sesuai kontrak API.
- Jangan mengubah dialog import atau file lain.
<!-- END TASK task-06-excel-template -->

<!-- BEGIN TASK task-07-section-crud -->
### task-07-section-crud — CRUD Rombel — Mutiara Mawar

**Page:** `lib/features/sections/presentation/pages/section_data_page.dart`

**Instruksi:**
- Implementasikan daftar, filter tahun ajaran dan tingkat, tambah, edit, serta penghapusan rombel.
- Sediakan pemilihan wali kelas menggunakan model `Section`, `AcademicYear`, dan `Employee`, dengan endpoint `/api/sections` dan `/api/employees/available-for-homeroom`.
- Jangan mengubah widget relasi siswa-rombel.
<!-- END TASK task-07-section-crud -->

<!-- BEGIN TASK task-08-student-section -->
### task-08-student-section — Hubungan Siswa dan Rombel — Vidya Sulton

**Page:** `lib/features/student_sections/presentation/pages/student_sections_page.dart`

**Instruksi:**
- Implementasikan penempatan siswa ke rombel, tampilan riwayat penempatan, perubahan status, dan pelepasan siswa.
- Gunakan endpoint student-sections yang tercantum di `openapi.yaml` dan tampilkan rombel serta status relasi siswa.
- Jangan mengubah page CRUD siswa atau CRUD rombel.
<!-- END TASK task-08-student-section -->

<!-- BEGIN TASK task-09-employee-crud -->
### task-09-employee-crud — CRUD Data Guru — Haydar Yahya

**Page:** `lib/features/employees/presentation/pages/employee_data_page.dart`

**Instruksi:**
- Implementasikan daftar, pencarian, filter, tambah, edit, dan penghapusan data guru/pegawai.
- Gunakan model `Employee` dan endpoint `/api/employees`; tampilkan serta kelola status akun terkait sesuai kontrak dan response API.
- Jangan mengubah task rombel.
<!-- END TASK task-09-employee-crud -->

<!-- BEGIN TASK task-10-promotion-status -->
### task-10-promotion-status — Kenaikan dan Status Siswa — Ardia Rahma

**Page:** `lib/features/promotions/presentation/pages/promotion_status_page.dart`

**Instruksi:**
- Sediakan pemilihan tahun ajaran dan rombel sumber/tujuan, lalu tampilkan preview kenaikan dari API.
- Sediakan pilihan status per siswa: naik, tinggal kelas, lulus, mutasi keluar, atau mutasi masuk; validasi pilihan sebelum konfirmasi.
- Gunakan model promosi dan kontrak API. Jangan mengeksekusi atau membatalkan batch dari widget ini.
<!-- END TASK task-10-promotion-status -->

<!-- BEGIN TASK task-11-promotion-execution -->
### task-11-promotion-execution — Eksekusi dan Pembatalan Kenaikan Kelas — Annisa Salsa

**Page:** `lib/features/promotions/presentation/pages/promotion_execution_page.dart`

**Instruksi:**
- Implementasikan konfirmasi eksekusi batch serta tampilan ringkasan hasil, riwayat, dan detail promosi menggunakan kontrak API.
- Sediakan aksi undo hanya saat server menyatakan batch masih dapat dibatalkan, dan jelaskan kondisi tersebut kepada pengguna.
- Jangan mengubah widget preview/status task-10.
<!-- END TASK task-11-promotion-execution -->

<!-- BEGIN TASK task-12-daily-notes -->
### task-12-daily-notes — Catatan Harian — Ardika Ikbar

**Page:** `lib/features/daily_notes/presentation/pages/daily_notes_page.dart`

**Instruksi:**
- Implementasikan daftar dan filter catatan berdasarkan tanggal, siswa, rombel, guru, tahun ajaran, kategori, dan status.
- Sediakan form tambah/edit dan aksi hapus menggunakan model `DailyNote` serta endpoint `/api/daily-notes`.
- Jangan mengubah navigasi atau model bersama.
<!-- END TASK task-12-daily-notes -->

<!-- BEGIN TASK task-13-school-bell -->
### task-13-school-bell — Bel Sekolah — Faidlur Rizqi

**Widget:** `lib/features/school_bells/presentation/pages/school_bells_page.dart`

**Instruksi:**
- Implementasikan pengelolaan jadwal bel dengan filter hari, tipe, dan status aktif.
- Sediakan pengelolaan jadwal pengecualian, form tambah/edit, penghapusan, dan aksi test.
- Gunakan model `SchoolBell` dan endpoint `/api/school-bells`. Jangan mengubah widget task lain.
<!-- END TASK task-13-school-bell -->

<!-- BEGIN TASK task-14-testing-integration -->
### task-14-testing-integration — Pengujian dan Integrasi API — Hafidz Ubaidillah

**Page:** `lib/features/shared/presentation/pages/api_integration_page.dart`

**Instruksi:**
- Buat panel smoke-check yang menampilkan status modul dari hasil pemeriksaan nyata yang diberikan aplikasi. Jangan membuat data palsu atau memanggil endpoint destruktif.
- Validasi bentuk request dan response terhadap `openapi.yaml`, lalu tambahkan pengujian widget/integrasi terkait di direktori `test/`.
- Panel ini boleh dikerjakan paralel. Koordinasikan perubahan router atau client bersama setelah task fitur lainnya selesai.
<!-- END TASK task-14-testing-integration -->

## Aturan kolaborasi

- Task-02 mencakup foundation database serta autentikasi/response lintas modul dan menjadi pengecualian dari aturan satu-file widget.
- Untuk task UI, ubah hanya file page/widget yang ditetapkan. Model dan OpenAPI adalah acuan bersama yang dikelola terpisah.
- Task-03/04/09/13 dapat dikerjakan paralel setelah kontrak dasar disepakati.
- Task-05, task-06, dan task-08 bergantung pada data siswa/rombel. Task UI mereka terisolasi per file.
- Task-10 mendahului task-11; task-12 memakai model dan referensi dari siswa, rombel, guru, dan tahun ajaran.
- Integrasi router, state management lintas halaman, dan client API bersama dilakukan setelah page selesai, bukan dengan mengedit file milik task lain.

## Hal yang perlu diselaraskan saat Swagger backend dibuat

- Kontrak Flutter menetapkan `PATCH /api/academic-years/{id}/activate`; route backend saat ini masih `POST`.
- Kontrak siswa menyediakan filter `academic_year_id`; implementasi backend saat ini perlu menambahkannya bila filter ini disetujui.
- Endpoint template harus mengirim file XLSX, bukan JSON placeholder.
- Kontrak aksi promosi mencantumkan `mutasi masuk`; pastikan eksekusi backend mendukungnya atau keluarkan dari kontrak sebelum Swagger dirilis.
- Seluruh list memakai bentuk pagination `{message,data,meta}`; samakan response endpoint yang saat ini mengembalikan array biasa.
- Response validasi menggunakan `{message:"Validation failed",errors:{...}}`; import per baris memakai `data.errors[]` dengan `sheet`, `row`, dan `reason`.
