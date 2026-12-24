import 'package:material_ui/material_ui.dart';
import 'package:teras_admin/features/academic_years/data/models/academic_year.dart';
import 'package:teras_admin/features/employees/data/models/employee.dart';
import 'package:teras_admin/features/sections/data/models/section.dart';
import 'package:teras_admin/features/sections/data/repositories/section_repository.dart';

class SectionDataPage extends StatefulWidget {
  const SectionDataPage({super.key});

  @override
  State<SectionDataPage> createState() => _SectionDataPageState();
}

class _SectionDataPageState extends State<SectionDataPage> {
  final _repository = SectionRepository();
  final _searchController = TextEditingController();

  List<Section> _sections = [];
  List<AcademicYear> _years = [];

  bool _loading = true;
  String? _error;
  int? _yearFilter;
  int? _gradeFilter;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final years = await _repository.getAcademicYears();
      final sections = await _repository.getSections(
        academicYearId: _yearFilter,
        grade: _gradeFilter,
        search: _searchController.text,
      );

      if (!mounted) return;

      setState(() {
        _years = years;
        _sections = sections;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = _friendlyError(e);
        _loading = false;
      });
    }
  }

  String _friendlyError(Object error) {
    final text = error.toString();

    if (text.contains('XMLHttpRequest') || text.contains('Failed to fetch')) {
      return 'Tidak dapat menghubungi API. Pastikan Laravel aktif dan alamat API_BASE_URL benar. Jika dibuka melalui Chrome, periksa juga konfigurasi CORS Laravel.';
    }

    return text.replaceFirst('SectionApiException: ', '');
  }

  String _yearName(int id) {
    for (final year in _years) {
      if (year.id == id) return year.name;
    }

    return 'Tahun ajaran #$id';
  }

  Future<void> _deleteSection(Section section) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus rombel?'),
        content: Text('Data "${section.name}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _repository.delete(section.id);

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Rombel berhasil dihapus.')));

      await _load();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_friendlyError(e))));
    }
  }

  Future<void> _openEditor([Section? section]) async {
    if (_years.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tambahkan tahun ajaran terlebih dahulu.'),
        ),
      );
      return;
    }

    final result = await showDialog<_SectionEditorResult>(
      context: context,
      builder: (_) => _SectionEditorDialog(
        years: _years,
        repository: _repository,
        section: section,
      ),
    );

    if (result == null || !mounted) return;

    try {
      if (section == null) {
        await _repository.create(
          academicYearId: result.academicYearId!,
          grade: result.grade!,
          name: result.name!,
          waliKelasId: result.waliKelasId,
        );
      } else {
        await _repository.update(
          section.id,
          academicYearId: result.academicYearId!,
          grade: result.grade!,
          name: result.name!,
          waliKelasId: result.waliKelasId,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data rombel berhasil disimpan.')),
      );

      await _load();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_friendlyError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Rombel', style: theme.textTheme.headlineMedium),
              ),
              OutlinedButton.icon(
                onPressed: _loading ? null : _load,
                icon: const Icon(Icons.refresh),
                label: const Text('Muat ulang'),
              ),
              const SizedBox(width: 10),
              FilledButton.icon(
                onPressed: _loading ? null : () => _openEditor(),
                icon: const Icon(Icons.add),
                label: const Text('Tambah rombel'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Kelola rombongan belajar, tingkat kelas, tahun ajaran, dan wali kelas.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 230,
                child: DropdownButtonFormField<int?>(
                  initialValue: _yearFilter,
                  decoration: const InputDecoration(
                    labelText: 'Tahun ajaran',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Semua tahun ajaran'),
                    ),
                    ..._years.map(
                      (year) => DropdownMenuItem<int?>(
                        value: year.id,
                        child: Text(year.name),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _yearFilter = value);
                  },
                ),
              ),
              SizedBox(
                width: 170,
                child: DropdownButtonFormField<int?>(
                  initialValue: _gradeFilter,
                  decoration: const InputDecoration(
                    labelText: 'Tingkat kelas',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Semua tingkat'),
                    ),
                    ...List.generate(
                      6,
                      (index) => DropdownMenuItem<int?>(
                        value: index + 1,
                        child: Text('Kelas ${index + 1}'),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _gradeFilter = value);
                  },
                ),
              ),
              SizedBox(
                width: 260,
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Cari nama rombel',
                    border: const OutlineInputBorder(),
                    isDense: true,
                    suffixIcon: IconButton(
                      tooltip: 'Cari',
                      icon: const Icon(Icons.search),
                      onPressed: _load,
                    ),
                  ),
                  onSubmitted: (_) => _load(),
                ),
              ),
              FilledButton.tonal(
                onPressed: _load,
                child: const Text('Terapkan filter'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_outlined, size: 42),
                  const SizedBox(height: 12),
                  const Text(
                    'Data rombel belum dapat dimuat',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(_error!, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _load,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (_sections.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.groups_outlined, size: 48),
            const SizedBox(height: 12),
            const Text('Belum ada data rombel.'),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.add),
              label: const Text('Tambah rombel'),
            ),
          ],
        ),
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Daftar rombongan belajar',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Text('${_sections.length} data'),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              itemCount: _sections.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = _sections[index];

                return ListTile(
                  leading: CircleAvatar(child: Text('${item.grade}')),
                  title: Text(
                    item.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${_yearName(item.academicYearId)} • '
                    'Kelas ${item.grade} • '
                    'Wali kelas ID: ${item.waliKelasId?.toString() ?? '-'}',
                  ),
                  trailing: Wrap(
                    spacing: 4,
                    children: [
                      IconButton(
                        tooltip: 'Edit',
                        onPressed: () => _openEditor(item),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: 'Hapus',
                        onPressed: () => _deleteSection(item),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionEditorResult {
  const _SectionEditorResult({
    required this.academicYearId,
    required this.grade,
    required this.name,
    required this.waliKelasId,
  });

  final int? academicYearId;
  final int? grade;
  final String? name;
  final int? waliKelasId;
}

class _SectionEditorDialog extends StatefulWidget {
  const _SectionEditorDialog({
    required this.years,
    required this.repository,
    this.section,
  });

  final List<AcademicYear> years;
  final SectionRepository repository;
  final Section? section;

  @override
  State<_SectionEditorDialog> createState() => _SectionEditorDialogState();
}

class _SectionEditorDialogState extends State<_SectionEditorDialog> {
  final _formKey = GlobalKey<FormState>();

  late final _nameController = TextEditingController(
    text: widget.section?.name ?? '',
  );

  late int? _yearId = widget.section?.academicYearId ?? widget.years.first.id;

  late int _grade = widget.section?.grade ?? 1;
  late int _teacherId = widget.section?.waliKelasId ?? 0;

  List<Employee> _teachers = [];
  bool _loadingTeachers = false;

  @override
  void initState() {
    super.initState();
    _loadTeachers();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadTeachers() async {
    if (_yearId == null) return;

    setState(() => _loadingTeachers = true);

    try {
      final result = await widget.repository.getAvailableTeachers(_yearId!);

      if (!mounted) return;

      setState(() {
        _teachers = result;
        _loadingTeachers = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() => _loadingTeachers = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.section == null ? 'Tambah rombel' : 'Edit rombel';

    return AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 430,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: _yearId,
                  decoration: const InputDecoration(labelText: 'Tahun ajaran'),
                  items: widget.years
                      .map(
                        (year) => DropdownMenuItem(
                          value: year.id,
                          child: Text(year.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _yearId = value;
                      _teacherId = 0;
                    });
                    _loadTeachers();
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: _grade,
                  decoration: const InputDecoration(labelText: 'Tingkat kelas'),
                  items: List.generate(
                    6,
                    (index) => DropdownMenuItem(
                      value: index + 1,
                      child: Text('Kelas ${index + 1}'),
                    ),
                  ),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _grade = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama rombel',
                    hintText: 'Contoh: 1A',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Nama rombel wajib diisi.'
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: _teacherId,
                  decoration: InputDecoration(
                    labelText: 'Wali kelas',
                    helperText: _loadingTeachers
                        ? 'Memuat daftar guru...'
                        : 'Pilih wali kelas (opsional)',
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: 0,
                      child: Text('Belum ditentukan'),
                    ),
                    ..._teachers.map(
                      (teacher) => DropdownMenuItem(
                        value: teacher.id,
                        child: Text(teacher.namaLengkap),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _teacherId = value ?? 0);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;

            Navigator.pop(
              context,
              _SectionEditorResult(
                academicYearId: _yearId,
                grade: _grade,
                name: _nameController.text.trim(),
                waliKelasId: _teacherId == 0 ? null : _teacherId,
              ),
            );
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
