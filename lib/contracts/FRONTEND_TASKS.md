# Pembagian Task Frontend Flutter

Dokumen ini membagi pekerjaan frontend dengan ID, urutan, judul, dan kontributor yang sama dengan pembagian backend. Setiap task UI memiliki satu file page/widget di feature masing-masing; kerjakan UI hanya di file yang ditetapkan. Jangan mengubah router, shell navigasi, API contract, atau model bersama. Integrasi antar-page dan routing ditangani pada task-14.

Model Flutter dikelompokkan di `lib/features/<feature>/data/models/` bersama feature terkait. Parser lintas feature ada di `lib/features/shared/data/parsers/`. Field relasi tetap berupa ID biasa; aplikasi tidak mengasumsikan adanya constrained foreign key di database. `lib/contracts/openapi.yaml` adalah kontrak yang diinginkan Flutter dan menjadi acuan integrasi Swagger backend.

Komentar `BEGIN TASK ...` dan `END TASK ...` membatasi area kerja. Pertahankan kedua marker tersebut. Untuk file model atau kontrak bersama, kontributor task UI cukup membaca file dan tidak mengubahnya.

## Daftar task dan prompt kerja

<!-- BEGIN TASK task-01-foundation-database -->
### task-01-foundation-database — Perbaikan Foundation Database — M Ferdli

**File UI:** tidak ada (task foundation/backend).

**Prompt:** Cocokkan seluruh kolom database dan relasi bernama standar dengan model Flutter di feature terkait. Foreign key constraint database memang tidak digunakan; jangan menambahkannya. Pastikan migrasi fresh konsisten dengan tipe, nullability, status, dan nama kolom yang dipakai oleh kontrak API. Jangan mengubah task page.
<!-- END TASK task-01-foundation-database -->

<!-- BEGIN TASK task-02-auth-response -->
### task-02-auth-response — Autentikasi, Response, dan Middleware — Muhammad Alyan

**File UI:** tidak ada (task auth/API lintas modul).

**Prompt:** Sediakan autentikasi Sanctum dan format response konsisten sesuai `lib/contracts/openapi.yaml`. Gunakan bearer token, response sukses `{message,data}`, pagination `{message,data,meta}`, validasi `{message,errors}`, serta status 401/403/404/422 yang dijelaskan kontrak. Jangan mengubah widget fitur.
<!-- END TASK task-02-auth-response -->

<!-- BEGIN TASK task-03-academic-year -->
### task-03-academic-year — CRUD Tahun Ajaran — Muh Tegar R

**Page:** `lib/features/academic_years/presentation/pages/academic_years_page.dart`

**Prompt:** Bangun UI daftar, pencarian, tambah/edit, aktifkan, dan hapus tahun ajaran di satu file page ini. Gunakan model `AcademicYear` dan kontrak endpoint `/api/academic-years`. Tangani loading, kosong, error, konfirmasi hapus, serta validasi tanggal. Jangan mengubah file lain.
<!-- END TASK task-03-academic-year -->

<!-- BEGIN TASK task-04-student-crud -->
### task-04-student-crud — CRUD Data Siswa — Ahmad Farrel

**Widget:** `lib/features/students/presentation/pages/student_data_page.dart`

**Prompt:** Bangun daftar/pencarian/filter siswa dan alur detail, tambah, edit, serta hapus pada satu page. Gunakan model `Student`, dukung pagination dan filter sesuai kontrak `/api/students`, termasuk tahun ajaran/rombel/status. Jangan mengimplementasikan import Excel di sini dan jangan mengubah file lain.
<!-- END TASK task-04-student-crud -->

<!-- BEGIN TASK task-05-student-excel-import -->
### task-05-student-excel-import — Import Excel Siswa — Muhammad Ilham R

**Widget:** `lib/features/students/presentation/widgets/import_students_dialog.dart`

**Prompt:** Buat alur pemilihan dan pengiriman file `.xlsx` melalui `POST /api/students/import`. Tampilkan ringkasan imported/skipped/failed dan detail error baris dari respons. Ikuti format sheet/header di kontrak API. Jangan mengubah widget CRUD siswa atau template.
<!-- END TASK task-05-student-excel-import -->

<!-- BEGIN TASK task-06-excel-template -->
### task-06-excel-template — Template Import Excel — Azzahra Nabila

**Page:** `lib/features/students/presentation/pages/student_import_template_page.dart`

**Prompt:** Buat UI unduh template dari `GET /api/students/import/template`, tampilkan status proses/error, dan sediakan instruksi format workbook dari kontrak. Jangan mengubah dialog import atau file lain.
<!-- END TASK task-06-excel-template -->

<!-- BEGIN TASK task-07-section-crud -->
### task-07-section-crud — CRUD Rombel — Mutiara Mawar

**Page:** `lib/features/sections/presentation/pages/section_data_page.dart`

**Prompt:** Buat daftar, filter tahun ajaran/tingkat, tambah/edit/hapus rombel serta pemilihan wali kelas. Gunakan `Section`, `AcademicYear`, dan `Employee`; ikuti kontrak `/api/sections` dan `/api/employees/available-for-homeroom`. Jangan mengubah widget relasi siswa-rombel.
<!-- END TASK task-07-section-crud -->

<!-- BEGIN TASK task-08-student-section -->
### task-08-student-section — Hubungan Siswa dan Rombel — Vidya Sulton

**Page:** `lib/features/student_sections/presentation/pages/student_sections_page.dart`

**Prompt:** Buat UI penempatan siswa ke rombel, riwayat penempatan, perubahan status, dan pelepasan anggota. Ikuti endpoint student-sections di kontrak API dan tampilkan bila relasi siswa memiliki rombel/status aktif. Jangan mengubah CRUD siswa maupun CRUD rombel.
<!-- END TASK task-08-student-section -->

<!-- BEGIN TASK task-09-employee-crud -->
### task-09-employee-crud — CRUD Data Guru — Haydar Yahya

**Page:** `lib/features/employees/presentation/pages/employee_data_page.dart`

**Prompt:** Buat daftar, pencarian/filter, tambah/edit/hapus data guru/pegawai serta status akun terkait. Gunakan model `Employee`, kontrak `/api/employees`, dan status response yang benar. Jangan mengubah task rombel.
<!-- END TASK task-09-employee-crud -->

<!-- BEGIN TASK task-10-promotion-status -->
### task-10-promotion-status — Kenaikan dan Status Siswa — Ardia Rahma

**Page:** `lib/features/promotions/presentation/pages/promotion_status_page.dart`

**Prompt:** Buat pemilihan tahun/rombel sumber dan tujuan, panggil preview kenaikan, lalu sediakan pilihan status per siswa (naik, tinggal kelas, lulus, mutasi keluar/masuk). Validasi pilihan sebelum konfirmasi. Gunakan model promosi dan kontrak API; jangan mengeksekusi atau membatalkan proses di widget ini.
<!-- END TASK task-10-promotion-status -->

<!-- BEGIN TASK task-11-promotion-execution -->
### task-11-promotion-execution — Eksekusi dan Pembatalan Kenaikan Kelas — Annisa Salsa

**Page:** `lib/features/promotions/presentation/pages/promotion_execution_page.dart`

**Prompt:** Buat konfirmasi eksekusi batch, ringkasan hasil, riwayat promosi, detail, dan aksi undo melalui kontrak API. Jelaskan bahwa undo hanya tersedia bila status server masih dapat dibatalkan. Jangan mengubah widget preview/status task-10.
<!-- END TASK task-11-promotion-execution -->

<!-- BEGIN TASK task-12-daily-notes -->
### task-12-daily-notes — Catatan Harian — Ardika Ikbar

**Page:** `lib/features/daily_notes/presentation/pages/daily_notes_page.dart`

**Prompt:** Buat daftar/filter catatan berdasarkan tanggal, siswa, rombel, guru, tahun ajaran, kategori/status, serta form tambah/edit dan hapus. Gunakan model `DailyNote` dan endpoint `/api/daily-notes`. Jangan mengubah navigasi atau model bersama.
<!-- END TASK task-12-daily-notes -->

<!-- BEGIN TASK task-13-school-bell -->
### task-13-school-bell — Bel Sekolah — Faidlur Rizqi

**Widget:** `lib/features/school_bells/presentation/pages/school_bells_page.dart`

**Prompt:** Buat pengelolaan jadwal bel, filter hari/tipe/aktif, jadwal pengecualian, form tambah/edit/hapus, dan aksi test. Gunakan model `SchoolBell` dan kontrak `/api/school-bells`. Jangan mengubah widget task lain.
<!-- END TASK task-13-school-bell -->

<!-- BEGIN TASK task-14-testing-integration -->
### task-14-testing-integration — Pengujian dan Integrasi API — Hafidz Ubaidillah

**Page:** `lib/features/shared/presentation/pages/api_integration_page.dart`

**Prompt:** Buat panel smoke-check integrasi yang menampilkan status modul berdasarkan hasil pemeriksaan yang diberikan aplikasi, tanpa membuat data palsu atau memanggil endpoint destruktif. Validasi request/response terhadap `openapi.yaml`; tulis pengujian widget/integrasi terpisah di direktori `test/` saat integrasi akhir. Hanya widget panel ini yang boleh dikerjakan paralel; perubahan router/client bersama dikoordinasikan setelah task lain selesai.
<!-- END TASK task-14-testing-integration -->

## Aturan kolaborasi

- Task-01 dan task-02 adalah pengecualian dari aturan satu-file widget.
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
