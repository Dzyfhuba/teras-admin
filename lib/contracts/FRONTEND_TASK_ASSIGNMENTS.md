# Penugasan Task Frontend Flutter

Dokumen ini mencatat kontributor, file kerja, dan rentang baris awal setiap task. Rentang baris bersifat inklusif dan mencakup marker `BEGIN TASK` / `END TASK`. Jika baris bergeser saat implementasi, marker task menjadi batas kerja utama; jangan mengedit file milik task lain.

Untuk task UI, hanya file pada kolom **File kerja UI** yang boleh diubah. File pada kolom **Referensi model/integrasi** disediakan sebagai acuan, bukan area kerja UI paralel. Task-01 dan task-02 merupakan pengecualian karena mencakup foundation database serta autentikasi/response lintas modul. Task-14 juga memiliki file tes integrasi terpisah sesuai prompt task.

| Task | Kontributor | File kerja UI / area kerja utama | Referensi model/integrasi |
|---|---|---|---|
| task-01-foundation-database — Perbaikan Foundation Database | M Ferdli | `lib/features/shared/data/parsers/api_model_parsers.dart:1-59` | Schema database dikerjakan pada backend; validasi model feature terkait. |
| task-02-auth-response — Autentikasi, Response, dan Middleware | Muhammad Alyan | `lib/features/auth/data/models/user_profile.dart:3-43` | Endpoint auth, middleware, dan envelope response dikerjakan pada backend. |
| task-03-academic-year — CRUD Tahun Ajaran | Muh Tegar R | `lib/features/academic_years/presentation/pages/academic_years_page.dart:3-45` | `lib/features/academic_years/data/models/academic_year.dart:3-47` |
| task-04-student-crud — CRUD Data Siswa | Ahmad Farrel | `lib/features/students/presentation/pages/student_data_page.dart:1-39` | `lib/features/students/data/models/student.dart:3-171` |
| task-05-student-excel-import — Import Excel Siswa | Muhammad Ilham R | `lib/features/students/presentation/widgets/import_students_dialog.dart:1-250` | `lib/features/students/data/repositories/student_import_repository.dart:8-66`; model hasil/error import di `lib/features/students/data/models/`. |
| task-06-excel-template — Template Import Excel | Azzahra Nabila | `lib/features/students/presentation/pages/student_import_template_page.dart:3-35` | Kontrak `GET /api/students/import/template` di `lib/contracts/openapi.yaml`. |
| task-07-section-crud — CRUD Rombel | Mutiara Mawar | `lib/features/sections/presentation/pages/section_data_page.dart:3-45` | `lib/features/sections/data/models/section.dart:3-43` |
| task-08-student-section — Hubungan Siswa dan Rombel | Vidya Sulton | `lib/features/student_sections/presentation/pages/student_sections_page.dart:3-34` | `lib/features/student_sections/data/models/student_section.dart:3-39` |
| task-09-employee-crud — CRUD Data Guru | Haydar Yahya | `lib/features/employees/presentation/pages/employee_data_page.dart:3-45` | `lib/features/employees/data/models/employee.dart:3-103` |
| task-10-promotion-status — Kenaikan dan Status Siswa | Ardia Rahma | `lib/features/promotions/presentation/pages/promotion_status_page.dart:3-34` | `lib/features/promotions/data/models/promotion.dart:3-63` |
| task-11-promotion-execution — Eksekusi dan Pembatalan Kenaikan Kelas | Annisa Salsa | `lib/features/promotions/presentation/pages/promotion_execution_page.dart:3-34` | `lib/features/promotions/data/models/promotion_item.dart:3-59` |
| task-12-daily-notes — Catatan Harian | Ardika Ikbar | `lib/features/daily_notes/presentation/pages/daily_notes_page.dart:3-45` | `lib/features/daily_notes/data/models/daily_note.dart:3-69` |
| task-13-school-bell — Bel Sekolah | Faidlur Rizqi | `lib/features/school_bells/presentation/pages/school_bells_page.dart:1-450` | Model: `lib/features/school_bells/data/models/school_bell.dart:3-97, 99-130`; repository: `lib/features/school_bells/data/repositories/school_bell_repository.dart:1-88`. |
| task-14-testing-integration — Pengujian dan Integrasi API | Hafidz Ubaidillah | `lib/features/shared/presentation/pages/api_integration_page.dart:3-60`; tes: `test/api_models_test.dart:6-59` | Kontrak `lib/contracts/openapi.yaml`; koordinasikan perubahan router/client bersama setelah task fitur siap. |

## Aturan batas kerja

- Jangan membuat kembali `lib/models/` atau `lib/task_widgets/`; semua model/page berada di direktori feature.
- Pertahankan marker task di awal dan akhir area yang ditugaskan.
- Perubahan model, repository, router, dan kontrak di luar area task harus dikoordinasikan terlebih dahulu.
- `lib/contracts/FRONTEND_TASKS.md` memuat prompt rinci serta perbedaan kontrak yang perlu diselaraskan dengan Swagger backend.
