import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teras_admin/features/academic_years/data/models/academic_year.dart';
import 'package:teras_admin/features/daily_notes/data/models/daily_note.dart';
import 'package:teras_admin/features/employees/data/models/employee.dart';
import 'package:teras_admin/features/sections/data/models/section.dart';
import 'package:teras_admin/features/shared/data/parsers/api_model_parsers.dart';
import 'package:teras_admin/features/students/data/models/student.dart';

// BEGIN TASK task-12-daily-notes
// Prompt: Implement daily-note list/filter/form UI here only; use the model and openapi.yaml.
class DailyNotesPage extends StatefulWidget {
  const DailyNotesPage({super.key});

  @override
  State<DailyNotesPage> createState() => _DailyNotesPageState();
}

class _DailyNotesPageState extends State<DailyNotesPage> {
  static const List<String> _categories = [
    'akademik',
    'perilaku',
    'kesehatan',
  ];
  static const List<String> _statuses = ['draft', 'published'];

  late final _DailyNoteApi _api = _DailyNoteApi();
  final TextEditingController _searchController = TextEditingController();

  List<DailyNote> _notes = const [];
  List<Student> _students = const [];
  List<Section> _sections = const [];
  List<Employee> _employees = const [];
  List<AcademicYear> _academicYears = const [];

  DateTime? _filterDate;
  int? _filterStudentId;
  int? _filterSectionId;
  int? _filterEmployeeId;
  int? _filterAcademicYearId;
  String? _filterCategory;
  String? _filterStatus;

  int _currentPage = 1;
  int _lastPage = 1;
  int _total = 0;

  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _showFilters = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    await Future.wait([_loadLookups(), _loadNotes(page: 1)]);
  }

  Future<void> _loadLookups() async {
    try {
      final results = await Future.wait([
        _api.fetchStudents(),
        _api.fetchSections(),
        _api.fetchEmployees(),
        _api.fetchAcademicYears(),
      ]);
      if (!mounted) return;
      setState(() {
        _students = results[0] as List<Student>;
        _sections = results[1] as List<Section>;
        _employees = results[2] as List<Employee>;
        _academicYears = results[3] as List<AcademicYear>;
      });
    } catch (_) {
      // Lookup opsional: daftar catatan tetap bisa berjalan dengan ID jika gagal.
    }
  }

  Future<void> _loadNotes({int? page}) async {
    final targetPage = page ?? _currentPage;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _api.fetchNotes(
        page: targetPage,
        date: _filterDate,
        studentId: _filterStudentId,
        sectionId: _filterSectionId,
        employeeId: _filterEmployeeId,
        academicYearId: _filterAcademicYearId,
        category: _filterCategory,
        status: _filterStatus,
        search: _searchController.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _notes = result.items;
        _currentPage = result.currentPage;
        _lastPage = result.lastPage;
        _total = result.total;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  int get _activeFilterCount {
    var count = 0;
    if (_filterDate != null) count++;
    if (_filterStudentId != null) count++;
    if (_filterSectionId != null) count++;
    if (_filterEmployeeId != null) count++;
    if (_filterAcademicYearId != null) count++;
    if (_filterCategory != null) count++;
    if (_filterStatus != null) count++;
    if (_searchController.text.trim().isNotEmpty) count++;
    return count;
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _filterDate = null;
      _filterStudentId = null;
      _filterSectionId = null;
      _filterEmployeeId = null;
      _filterAcademicYearId = null;
      _filterCategory = null;
      _filterStatus = null;
    });
    _loadNotes(page: 1);
  }

  Future<void> _pickFilterDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _filterDate ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null) return;
    setState(() => _filterDate = picked);
    _loadNotes(page: 1);
  }

  Future<void> _openFormDialog({DailyNote? existing}) async {
    final payload = await showDialog<Map<String, Object?>>(
      context: context,
      builder: (context) => _DailyNoteFormDialog(
        existing: existing,
        students: _students,
        sections: _sections,
        employees: _employees,
        academicYears: _academicYears,
      ),
    );
    if (payload == null) return;

    setState(() => _isSubmitting = true);
    try {
      if (existing == null) {
        await _api.createNote(payload);
        _showSnackBar('Catatan harian berhasil ditambahkan.');
      } else {
        await _api.updateNote(existing.id, payload);
        _showSnackBar('Catatan harian berhasil diperbarui.');
      }
      await _loadNotes(page: existing == null ? 1 : _currentPage);
    } catch (e) {
      _showSnackBar(e.toString(), isError: true);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _confirmDelete(DailyNote note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Catatan Harian'),
        content: Text(
          'Yakin ingin menghapus catatan "${note.title?.isNotEmpty == true ? note.title : 'Tanpa Judul'}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _isSubmitting = true);
    try {
      await _api.deleteNote(note.id);
      _showSnackBar('Catatan harian berhasil dihapus.');
      await _loadNotes(page: _currentPage);
    } catch (e) {
      _showSnackBar(e.toString(), isError: true);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  String _studentName(int? id) {
    if (id == null) return '-';
    for (final s in _students) {
      if (s.id == id) return s.namaLengkap;
    }
    return 'Siswa #$id';
  }

  String _sectionName(int? id) {
    if (id == null) return '-';
    for (final s in _sections) {
      if (s.id == id) return 'Kelas ${s.grade} - ${s.name}';
    }
    return 'Rombel #$id';
  }

  String _employeeName(int? id) {
    if (id == null) return '-';
    for (final e in _employees) {
      if (e.id == id) return e.namaLengkap;
    }
    return 'Guru #$id';
  }

  String _academicYearName(int? id) {
    if (id == null) return '-';
    for (final y in _academicYears) {
      if (y.id == id) return y.name;
    }
    return 'TA #$id';
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth <= 800;
        return Padding(
          padding: EdgeInsets.all(isMobile ? 12 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPageHeader(isMobile),
              SizedBox(height: isMobile ? 12 : 16),
              _buildFilterSection(isMobile),
              SizedBox(height: isMobile ? 12 : 16),
              if (_isSubmitting) const LinearProgressIndicator(),
              Expanded(child: _buildBody()),
              const SizedBox(height: 12),
              _buildPaginationBar(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPageHeader(bool isMobile) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Catatan Harian',
                style: isMobile
                    ? Theme.of(context).textTheme.headlineSmall
                    : Theme.of(context).textTheme.headlineMedium,
              ),
              if (isMobile) ...[
                const SizedBox(height: 2),
                Text(
                  'Kelola catatan harian siswa & rombel',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        IconButton(
          tooltip: 'Muat ulang',
          onPressed: _isLoading ? null : () => _loadNotes(page: _currentPage),
          icon: const Icon(Icons.refresh),
        ),
        const SizedBox(width: 4),
        FilledButton.icon(
          onPressed: _isSubmitting ? null : () => _openFormDialog(),
          icon: const Icon(Icons.add),
          label: Text(isMobile ? 'Tambah' : 'Buat catatan'),
        ),
      ],
    );
  }

  Widget _buildFilterSection(bool isMobile) {
    if (isMobile) {
      final activeCount = _activeFilterCount;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Cari judul / isi...',
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    isDense: true,
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _loadNotes(page: 1);
                            },
                          )
                        : null,
                  ),
                  onSubmitted: (_) => _loadNotes(page: 1),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => setState(() => _showFilters = !_showFilters),
                icon: Icon(
                  _showFilters ? Icons.expand_less : Icons.filter_list,
                ),
                label: Text(
                  activeCount > 0 ? 'Filter ($activeCount)' : 'Filter',
                ),
              ),
            ],
          ),
          if (_showFilters) ...[
            const SizedBox(height: 8),
            _buildFilterCard(isMobile: true),
          ],
        ],
      );
    }
    return _buildFilterCard(isMobile: false);
  }

  Widget _buildFilterCard({required bool isMobile}) {
    final fieldWidth = isMobile ? double.infinity : 190.0;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (!isMobile)
              SizedBox(
                width: 240,
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Cari judul / isi',
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    isDense: true,
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _loadNotes(page: 1);
                            },
                          )
                        : null,
                  ),
                  onSubmitted: (_) => _loadNotes(page: 1),
                ),
              ),
            Row(
              mainAxisSize: isMobile ? MainAxisSize.max : MainAxisSize.min,
              children: [
                OutlinedButton.icon(
                  onPressed: _pickFilterDate,
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: Text(
                    _filterDate == null
                        ? 'Semua Tanggal'
                        : dateOnly(_filterDate) ?? '-',
                  ),
                ),
                if (_filterDate != null)
                  IconButton(
                    tooltip: 'Hapus filter tanggal',
                    onPressed: () {
                      setState(() => _filterDate = null);
                      _loadNotes(page: 1);
                    },
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
            SizedBox(
              width: fieldWidth,
              child: DropdownButtonFormField<int?>(
                key: ValueKey('filter_student_$_filterStudentId'),
                initialValue: _filterStudentId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Siswa',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Semua Siswa'),
                  ),
                  ..._students.map(
                    (s) => DropdownMenuItem<int?>(
                      value: s.id,
                      child: Text(s.namaLengkap, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _filterStudentId = value);
                  _loadNotes(page: 1);
                },
              ),
            ),
            SizedBox(
              width: fieldWidth,
              child: DropdownButtonFormField<int?>(
                key: ValueKey('filter_section_$_filterSectionId'),
                initialValue: _filterSectionId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Rombel',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Semua Rombel'),
                  ),
                  ..._sections.map(
                    (s) => DropdownMenuItem<int?>(
                      value: s.id,
                      child: Text(
                        'Kelas ${s.grade} - ${s.name}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _filterSectionId = value);
                  _loadNotes(page: 1);
                },
              ),
            ),
            SizedBox(
              width: fieldWidth,
              child: DropdownButtonFormField<int?>(
                key: ValueKey('filter_employee_$_filterEmployeeId'),
                initialValue: _filterEmployeeId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Guru',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Semua Guru'),
                  ),
                  ..._employees.map(
                    (e) => DropdownMenuItem<int?>(
                      value: e.id,
                      child: Text(e.namaLengkap, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _filterEmployeeId = value);
                  _loadNotes(page: 1);
                },
              ),
            ),
            SizedBox(
              width: fieldWidth,
              child: DropdownButtonFormField<int?>(
                key: ValueKey('filter_ay_$_filterAcademicYearId'),
                initialValue: _filterAcademicYearId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Tahun Ajaran',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Semua TA'),
                  ),
                  ..._academicYears.map(
                    (y) => DropdownMenuItem<int?>(
                      value: y.id,
                      child: Text(y.name, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _filterAcademicYearId = value);
                  _loadNotes(page: 1);
                },
              ),
            ),
            SizedBox(
              width: isMobile ? double.infinity : 160,
              child: DropdownButtonFormField<String?>(
                key: ValueKey('filter_category_$_filterCategory'),
                initialValue: _filterCategory,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Semua Kategori'),
                  ),
                  ..._categories.map(
                    (c) => DropdownMenuItem<String?>(value: c, child: Text(c)),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _filterCategory = value);
                  _loadNotes(page: 1);
                },
              ),
            ),
            SizedBox(
              width: isMobile ? double.infinity : 150,
              child: DropdownButtonFormField<String?>(
                key: ValueKey('filter_status_$_filterStatus'),
                initialValue: _filterStatus,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Semua Status'),
                  ),
                  ..._statuses.map(
                    (s) => DropdownMenuItem<String?>(value: s, child: Text(s)),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _filterStatus = value);
                  _loadNotes(page: 1);
                },
              ),
            ),
            TextButton.icon(
              onPressed: _resetFilters,
              icon: const Icon(Icons.filter_alt_off_outlined),
              label: const Text('Reset'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => _loadNotes(page: _currentPage),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    if (_notes.isEmpty) {
      return const Center(
        child: Text('Belum ada catatan harian yang sesuai filter.'),
      );
    }

    return ListView.separated(
      itemCount: _notes.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final note = _notes[index];
        final title = note.title?.trim().isNotEmpty == true
            ? note.title!
            : 'Tanpa Judul';
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Edit',
                      onPressed: _isSubmitting
                          ? null
                          : () => _openFormDialog(existing: note),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      tooltip: 'Hapus',
                      onPressed: _isSubmitting
                          ? null
                          : () => _confirmDelete(note),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
                if (note.category != null || note.status != null) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      if (note.category != null) Chip(label: Text(note.category!)),
                      if (note.status != null) Chip(label: Text(note.status!)),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                Text(note.content),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  children: [
                    Text('Tanggal: ${dateOnly(note.date) ?? '-'}'),
                    Text('Siswa: ${_studentName(note.studentId)}'),
                    Text('Rombel: ${_sectionName(note.sectionId)}'),
                    Text('Guru: ${_employeeName(note.employeeId)}'),
                    Text('TA: ${_academicYearName(note.academicYearId)}'),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPaginationBar() {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('Total: $_total catatan (Hal. $_currentPage/$_lastPage)'),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton(
                onPressed: !_isLoading && _currentPage > 1
                    ? () => _loadNotes(page: _currentPage - 1)
                    : null,
                child: const Text('Sebelumnya'),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: !_isLoading && _currentPage < _lastPage
                    ? () => _loadNotes(page: _currentPage + 1)
                    : null,
                child: const Text('Berikutnya'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DailyNoteFormDialog extends StatefulWidget {
  const _DailyNoteFormDialog({
    required this.students,
    required this.sections,
    required this.employees,
    required this.academicYears,
    this.existing,
  });

  final DailyNote? existing;
  final List<Student> students;
  final List<Section> sections;
  final List<Employee> employees;
  final List<AcademicYear> academicYears;

  @override
  State<_DailyNoteFormDialog> createState() => _DailyNoteFormDialogState();
}

class _DailyNoteFormDialogState extends State<_DailyNoteFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;

  late DateTime _date;
  int? _studentId;
  int? _sectionId;
  int? _employeeId;
  int? _academicYearId;
  String? _category;
  String _status = 'draft';

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _contentController = TextEditingController(text: existing?.content ?? '');
    _date = existing?.date ?? DateTime.now();
    _studentId = existing?.studentId;
    _sectionId = existing?.sectionId;
    _employeeId = existing?.employeeId;
    _academicYearId = existing?.academicYearId;
    _category = existing?.category;
    _status = existing?.status ?? 'draft';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final title = _titleController.text.trim();
    Navigator.of(context).pop(<String, Object?>{
      'student_id': _studentId,
      'section_id': _sectionId,
      'employee_id': _employeeId,
      'academic_year_id': _academicYearId,
      'date': dateOnly(_date),
      'title': title.isEmpty ? null : title,
      'content': _contentController.text.trim(),
      'category': _category,
      'status': _status,
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return AlertDialog(
      title: Text(isEdit ? 'Edit Catatan Harian' : 'Buat Catatan Harian'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickDate,
                        icon: const Icon(Icons.calendar_today_outlined),
                        label: Text('Tanggal: ${dateOnly(_date)}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Judul (opsional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _contentController,
                  minLines: 3,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    labelText: 'Isi Catatan *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Isi catatan wajib diisi.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int?>(
                  initialValue: _studentId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Siswa (opsional)',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Tidak dipilih'),
                    ),
                    ...widget.students.map(
                      (s) => DropdownMenuItem<int?>(
                        value: s.id,
                        child: Text(s.namaLengkap),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _studentId = v),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int?>(
                  initialValue: _sectionId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Rombel (opsional)',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Tidak dipilih'),
                    ),
                    ...widget.sections.map(
                      (s) => DropdownMenuItem<int?>(
                        value: s.id,
                        child: Text('Kelas ${s.grade} - ${s.name}'),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _sectionId = v),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int?>(
                  initialValue: _employeeId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Guru (opsional)',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Tidak dipilih'),
                    ),
                    ...widget.employees.map(
                      (e) => DropdownMenuItem<int?>(
                        value: e.id,
                        child: Text(e.namaLengkap),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _employeeId = v),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int?>(
                  initialValue: _academicYearId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Tahun Ajaran (opsional)',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Tidak dipilih'),
                    ),
                    ...widget.academicYears.map(
                      (y) => DropdownMenuItem<int?>(
                        value: y.id,
                        child: Text(y.name),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _academicYearId = v),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        initialValue: _category,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Kategori',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Tidak dipilih'),
                          ),
                          DropdownMenuItem<String?>(
                            value: 'akademik',
                            child: Text('akademik'),
                          ),
                          DropdownMenuItem<String?>(
                            value: 'perilaku',
                            child: Text('perilaku'),
                          ),
                          DropdownMenuItem<String?>(
                            value: 'kesehatan',
                            child: Text('kesehatan'),
                          ),
                        ],
                        onChanged: (v) => setState(() => _category = v),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _status,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'draft', child: Text('draft')),
                          DropdownMenuItem(
                            value: 'published',
                            child: Text('published'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _status = v);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(isEdit ? 'Simpan Perubahan' : 'Simpan'),
        ),
      ],
    );
  }
}

class _DailyNotePageResult {
  const _DailyNotePageResult({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  final List<DailyNote> items;
  final int currentPage;
  final int lastPage;
  final int total;
}

class _DailyNoteApi {
  _DailyNoteApi()
    : _dio = Dio(
        BaseOptions(
          baseUrl: dotenv.get('API_BASE_URL'),
          validateStatus: (status) => status != null,
          headers: {
            'Authorization': 'Bearer ${dotenv.get('API_TOKEN')}',
            'Accept': 'application/json',
          },
        ),
      );

  final Dio _dio;

  Future<_DailyNotePageResult> fetchNotes({
    int page = 1,
    DateTime? date,
    int? studentId,
    int? sectionId,
    int? employeeId,
    int? academicYearId,
    String? category,
    String? status,
    String? search,
  }) async {
    final query = <String, Object?>{'page': page, 'per_page': 15};
    if (date != null) query['date'] = dateOnly(date);
    if (studentId != null) query['student_id'] = studentId;
    if (sectionId != null) query['section_id'] = sectionId;
    if (employeeId != null) query['employee_id'] = employeeId;
    if (academicYearId != null) query['academic_year_id'] = academicYearId;
    if (category != null && category.isNotEmpty) query['category'] = category;
    if (status != null && status.isNotEmpty) query['status'] = status;
    if (search != null && search.isNotEmpty) query['search'] = search;

    final response = await _dio.get<Object?>(
      '/api/daily-notes',
      queryParameters: query,
    );
    _ensureSuccess(response);

    final body = response.data;
    final rawList = body is Map && body['data'] is List
        ? body['data'] as List
        : body is List
        ? body
        : throw const FormatException('Format respons catatan harian tidak valid.');

    final meta = body is Map && body['meta'] is Map
        ? Map<String, dynamic>.from(body['meta'] as Map)
        : const <String, dynamic>{};

    return _DailyNotePageResult(
      items: rawList
          .whereType<Map>()
          .map((e) => DailyNote.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      currentPage: (meta['current_page'] as num?)?.toInt() ?? page,
      lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
      total: (meta['total'] as num?)?.toInt() ?? rawList.length,
    );
  }

  Future<void> createNote(Map<String, Object?> payload) async {
    final response = await _dio.post<Object?>('/api/daily-notes', data: payload);
    _ensureSuccess(response);
  }

  Future<void> updateNote(int id, Map<String, Object?> payload) async {
    final response = await _dio.patch<Object?>(
      '/api/daily-notes/$id',
      data: payload,
    );
    _ensureSuccess(response);
  }

  Future<void> deleteNote(int id) async {
    final response = await _dio.delete<Object?>('/api/daily-notes/$id');
    _ensureSuccess(response);
  }

  Future<List<Student>> fetchStudents() async => _fetchList(
    '/api/students',
    Student.fromJson,
    query: const {'per_page': 100},
  );

  Future<List<Section>> fetchSections() async => _fetchList(
    '/api/sections',
    Section.fromJson,
    query: const {'per_page': 100},
  );

  Future<List<Employee>> fetchEmployees() async => _fetchList(
    '/api/employees',
    Employee.fromJson,
    query: const {'per_page': 100},
  );

  Future<List<AcademicYear>> fetchAcademicYears() async =>
      _fetchList('/api/academic-years', AcademicYear.fromJson);

  Future<List<T>> _fetchList<T>(
    String path,
    T Function(Map<String, dynamic>) fromJson, {
    Map<String, Object?>? query,
  }) async {
    final response = await _dio.get<Object?>(path, queryParameters: query);
    _ensureSuccess(response);
    final body = response.data;
    final raw = body is Map && body['data'] is List
        ? body['data'] as List
        : body is List
        ? body
        : const [];
    return raw
        .whereType<Map>()
        .map((e) => fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  void _ensureSuccess(Response<Object?> response) {
    final code = response.statusCode ?? 0;
    if (code < 200 || code >= 300) {
      final data = response.data;
      final message = data is Map && data['message'] is String
          ? data['message'] as String
          : 'Permintaan gagal (HTTP $code).';
      throw Exception(message);
    }
  }
}
// END TASK task-12-daily-notes