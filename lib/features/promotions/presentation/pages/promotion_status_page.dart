import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teras_admin/features/shared/data/parsers/api_model_parsers.dart';

// BEGIN TASK task-10-promotion-status

enum PromotionAction {
  naik,
  tinggalKelas,
  lulus,
  mutasiKeluar,
  mutasiMasuk,
}

extension PromotionActionExtension on PromotionAction {
  String get apiValue {
    switch (this) {
      case PromotionAction.naik:
        return 'naik';
      case PromotionAction.tinggalKelas:
        return 'tinggal kelas';
      case PromotionAction.lulus:
        return 'lulus';
      case PromotionAction.mutasiKeluar:
        return 'mutasi keluar';
      case PromotionAction.mutasiMasuk:
        return 'mutasi masuk';
    }
  }

  String get label {
    switch (this) {
      case PromotionAction.naik:
        return 'Naik';
      case PromotionAction.tinggalKelas:
        return 'Tinggal Kelas';
      case PromotionAction.lulus:
        return 'Lulus';
      case PromotionAction.mutasiKeluar:
        return 'Mutasi Keluar';
      case PromotionAction.mutasiMasuk:
        return 'Mutasi Masuk';
    }
  }
}

class PromotionPreviewStudent {
  const PromotionPreviewStudent({
    required this.studentId,
    required this.studentName,
    this.nis,
    this.sourceSectionName,
    this.action,
    this.targetSectionId,
  });

  final int studentId;
  final String studentName;
  final String? nis;
  final String? sourceSectionName;
  final PromotionAction? action;
  final int? targetSectionId;
}

class PromotionAcademicYear {
  const PromotionAcademicYear({
    required this.id,
    required this.name,
    required this.isActive,
  });

  final int id;
  final String name;
  final bool isActive;


  factory PromotionAcademicYear.fromJson(Map<String, dynamic> json) {
    return PromotionAcademicYear(
      id: requiredInt(json, 'id'),
      name: requiredString(json, 'name'),
      isActive: requiredBool(json, 'is_active'),
      );
  }
}

class PromotionSection {
  const PromotionSection({
    required this.id,
    required this.name,
    required this.academicYearId,
    this.grade,
  });

  final int id;
  final String name;
  final int academicYearId;
  final int? grade;

  factory PromotionSection.fromJson(Map<String, dynamic> json) {
    return PromotionSection(
      id: requiredInt(json, 'id'),
      name: requiredString(json, 'name'),
      academicYearId: requiredInt(json, 'academic_year_id'),
      grade: optionalInt(json, 'grade'),
    );
  }
}

class PromotionStatusPage extends StatefulWidget {
  const PromotionStatusPage({super.key});

  @override
  State<PromotionStatusPage> createState() => _PromotionStatusPageState();
}

class _PromotionStatusPageState extends State<PromotionStatusPage> {
  late final Dio _dio;

  List<PromotionAcademicYear> _academicYears = [];
  List<PromotionSection> _sourceSections = [];
  List<PromotionSection> _targetSections = [];
  final List<PromotionPreviewStudent> _students = [];

  int? _sourceAcademicYearId;
  int? _targetAcademicYearId;
  int? _sourceSectionId;
  int? _targetSectionId;

  bool _isLoading = false;
  String? _errorMessage;
  bool _previewLoaded = false;

  @override
  void initState() {
    super.initState();

    _dio = Dio(
      BaseOptions(
        baseUrl: dotenv.get('API_BASE_URL'),
        validateStatus: (status) => status != null,
        headers: {
          'Authorization': 'Bearer ${dotenv.get('API_TOKEN')}',
          'Accept': 'application/json',
        },
      ),
    );

    _loadAcademicYears();
  }

  void _checkResponse(Response<Object?> response) {
    final status = response.statusCode;

    if (status == null || status < 200 || status >= 300) {
      final data = response.data;
      final message = data is Map && data['message'] is String
          ? data['message'] as String
          : 'Permintaan gagal (HTTP ${status ?? 'unknown'}).';

      throw Exception(message);
    }
  }

  List<dynamic> _extractList(Object? response) {
    if (response is! Map || response['data'] is! List) {
      throw const FormatException(
        'Format daftar data dari API tidak sesuai.',
      );
    }

    return response['data'] as List;
  }

  Future<void> _loadAcademicYears() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _dio.get<Object?>(
        '/api/academic-years',
        queryParameters: {'per_page': 100},
      );

      _checkResponse(response);

      final years = _extractList(response.data)
          .map((item) {
            if (item is! Map) {
              throw const FormatException(
                'Data tahun ajaran tidak valid.',
              );
            }

            return PromotionAcademicYear.fromJson(
              Map<String, dynamic>.from(item),
            );
          })
          .toList();

      if (!mounted) return;

      setState(() {
        _academicYears = years;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Gagal mengambil tahun ajaran: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<List<PromotionSection>> _fetchSections(int yearId) async {
    final response = await _dio.get<Object?>(
      '/api/sections',
      queryParameters: {
        'academic_year_id': yearId,
        'per_page': 100,
      },
    );

    _checkResponse(response);

    return _extractList(response.data).map((item) {
      if (item is! Map) {
        throw const FormatException('Data rombel tidak valid.');
      }

      return PromotionSection.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }

  Future<void> _onSourceYearChanged(int? value) async {
    setState(() {
      _sourceAcademicYearId = value;
      _sourceSectionId = null;
      _sourceSections = [];
      _students.clear();
      _previewLoaded = false;
    });

    if (value == null) return;

    try {
      final sections = await _fetchSections(value);

      if (!mounted || _sourceAcademicYearId != value) return;

      setState(() {
        _sourceSections = sections;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Gagal mengambil rombel asal: $error';
      });
    }
  }

  Future<void> _onTargetYearChanged(int? value) async {
    setState(() {
      _targetAcademicYearId = value;
      _targetSectionId = null;
      _targetSections = [];
      _students.clear();
      _previewLoaded = false;
    });

    if (value == null) return;

    try {
      final sections = await _fetchSections(value);

      if (!mounted || _targetAcademicYearId != value) return;

      setState(() {
        _targetSections = sections;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Gagal mengambil rombel tujuan: $error';
      });
    }
  }

  Future<void> _showPreview() async {
    if (_sourceAcademicYearId == null ||
        _targetAcademicYearId == null ||
        _sourceSectionId == null ||
        _targetSectionId == null) {
      setState(() {
        _errorMessage =
            'Pilih tahun ajaran asal, tahun ajaran tujuan, '
            'rombel asal, dan rombel tujuan terlebih dahulu.';
      });
      return;
    }

    if (_sourceAcademicYearId == _targetAcademicYearId) {
      setState(() {
        _errorMessage =
            'Tahun ajaran sumber dan tujuan tidak boleh sama.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _students.clear();
      _previewLoaded = false;
    });

    try {
      // Ambil siswa aktif berdasarkan rombel asal.
      final response = await _dio.get<Object?>(
        '/api/students',
        queryParameters: {
          'section_id': _sourceSectionId,
          'status': 'aktif',
          'per_page': 100,
        },
      );

      _checkResponse(response);

      final rawStudents = _extractList(response.data);

      final selectedSection = _sourceSections.firstWhere(
        (section) => section.id == _sourceSectionId,
      );

      final students = rawStudents.map((item) {
        if (item is! Map) {
          throw const FormatException('Data siswa tidak valid.');
        }

        final data = Map<String, dynamic>.from(item);
        final id = data['id'];
        final name = data['nama_lengkap'];

        if (id is! num || name is! String) {
          throw const FormatException(
            'ID atau nama siswa tidak sesuai format API.',
          );
        }

        return PromotionPreviewStudent(
          studentId: id.toInt(),
          studentName: name,
          nis: data['nis']?.toString(),
          sourceSectionName: selectedSection.name,
        );
      }).toList();

      if (!mounted) return;

      setState(() {
        _students.addAll(students);
        _previewLoaded = true;

        if (students.isEmpty) {
          _errorMessage =
              'Tidak ditemukan siswa aktif pada rombel asal.';
        }
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Gagal menampilkan preview: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _updateStudentAction(
    int studentId,
    PromotionAction? action,
  ) {
    setState(() {
      final index = _students.indexWhere(
        (student) => student.studentId == studentId,
      );

      if (index == -1) return;

      final student = _students[index];

      _students[index] = PromotionPreviewStudent(
        studentId: student.studentId,
        studentName: student.studentName,
        nis: student.nis,
        sourceSectionName: student.sourceSectionName,
        action: action,
        targetSectionId: student.targetSectionId,
      );
    });
  }

  bool get _areAllStudentsAssigned {
    return _students.isNotEmpty &&
        _students.every((student) => student.action != null);
  }

  Map<PromotionAction, int> get _statusSummary {
    return {
      for (final action in PromotionAction.values)
        action: _students
            .where((student) => student.action == action)
            .length,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Preview Kenaikan dan Status Siswa',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'Pilih tahun ajaran dan rombel untuk menentukan '
            'status setiap siswa.',
          ),
          const SizedBox(height: 24),

          const Text(
            'Tahun Ajaran',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          DropdownButtonFormField<int>(
            key: ValueKey('source-year-$_sourceAcademicYearId'),
            initialValue: _sourceAcademicYearId,
            decoration: const InputDecoration(
              labelText: 'Tahun Ajaran Asal',
              border: OutlineInputBorder(),
            ),
            items: _academicYears.map((year) {
              return DropdownMenuItem(
                value: year.id,
                child: Text(year.name),
              );
            }).toList(),
            onChanged: _isLoading ? null : _onSourceYearChanged,
          ),
          const SizedBox(height: 16),

          DropdownButtonFormField<int>(
            key: ValueKey('target-year-$_targetAcademicYearId'),
            initialValue: _targetAcademicYearId,
            decoration: const InputDecoration(
              labelText: 'Tahun Ajaran Tujuan',
              border: OutlineInputBorder(),
            ),
            items: _academicYears.map((year) {
              return DropdownMenuItem(
                value: year.id,
                child: Text(year.name),
              );
            }).toList(),
            onChanged: _isLoading ? null : _onTargetYearChanged,
          ),
          const SizedBox(height: 24),

          const Text(
            'Rombel',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          DropdownButtonFormField<int>(
            key: ValueKey('source-section-$_sourceSectionId'),
            initialValue: _sourceSectionId,
            decoration: const InputDecoration(
              labelText: 'Rombel Asal',
              border: OutlineInputBorder(),
            ),
            items: _sourceSections.map((section) {
              return DropdownMenuItem(
                value: section.id,
                child: Text('Kelas ${section.grade} - ${section.name}'),
              );
            }).toList(),
            onChanged: _isLoading
              ? null
              : (value) {
                  if (value != null && value == _targetSectionId) {
                    setState(() {
                      _errorMessage =
                          'Rombel asal dan tujuan tidak boleh sama.';
                    });
                    return;
                  }

                  setState(() {
                    _sourceSectionId = value;
                    _students.clear();
                    _previewLoaded = false;
                    _errorMessage = null;
                  });
                },
          ),
          const SizedBox(height: 16),

          DropdownButtonFormField<int>(
            key: ValueKey('target-section-$_targetSectionId'),
            initialValue: _targetSectionId,
            decoration: const InputDecoration(
              labelText: 'Rombel Tujuan',
              border: OutlineInputBorder(),
            ),
            items: _targetSections.map((section) {
              return DropdownMenuItem(
                value: section.id,
                child: Text('Kelas ${section.grade} - ${section.name}'),
              );
            }).toList(),
            onChanged: _isLoading
              ? null
              : (value) {
                  if (value != null && value == _sourceSectionId) {
                    setState(() {
                      _errorMessage =
                          'Rombel asal dan tujuan tidak boleh sama.';
                    });
                    return;
                  }

                  setState(() {
                    _targetSectionId = value;
                    _students.clear();
                    _previewLoaded = false;
                    _errorMessage = null;
                  });
                },
          ),
          const SizedBox(height: 24),

          if (_errorMessage != null) ...[
            Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 12),
          ],

          if (_isLoading)
            const Center(child: CircularProgressIndicator()),

          const Text(
            'Daftar Siswa',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          if (_students.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Belum ada data siswa. Pilih tahun ajaran '
                  'dan rombel, lalu tampilkan preview.',
                ),
              ),
            )
          else
            ..._students.map(
              (student) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.studentName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (student.nis != null)
                        Text('NIS: ${student.nis}'),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<PromotionAction>(
                        key: ValueKey(
                          '${student.studentId}-${student.action}',
                        ),
                        initialValue: student.action,
                        decoration: const InputDecoration(
                          labelText: 'Status Siswa',
                          border: OutlineInputBorder(),
                        ),
                        items: PromotionAction.values.map((action) {
                          return DropdownMenuItem(
                            value: action,
                            child: Text(action.label),
                          );
                        }).toList(),
                        onChanged: (value) {
                          _updateStudentAction(
                            student.studentId,
                            value,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),

          const SizedBox(height: 24),

          FilledButton(
            onPressed: _isLoading ? null : _showPreview,
            child: const Text('Tampilkan Preview'),
          ),

          if (_previewLoaded) ...[
            const SizedBox(height: 12),
            Text(
              _areAllStudentsAssigned
                  ? 'Semua siswa sudah memiliki status.'
                  : 'Masih ada siswa yang belum memiliki status.',
            ),
            const SizedBox(height: 12),
            const Text(
              'Ringkasan Status Siswa',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...PromotionAction.values.map(
              (action) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(action.label),
                    Text('${_statusSummary[action] ?? 0} siswa'),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    ),
    );
  }
}
// END TASK task-10-promotion-status