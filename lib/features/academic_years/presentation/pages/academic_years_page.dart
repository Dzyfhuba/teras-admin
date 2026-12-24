import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teras_admin/features/academic_years/data/models/academic_year.dart';
import 'package:teras_admin/features/shared/data/parsers/api_model_parsers.dart';

// BEGIN TASK task-03-academic-year
// Prompt: Implement the complete academic-year UI here only; follow openapi.yaml.
class AcademicYearsPage extends StatefulWidget {
  const AcademicYearsPage({super.key, this.dio});

  final Dio? dio;

  @override
  State<AcademicYearsPage> createState() => _AcademicYearsPageState();
}

class _AcademicYearsPageState extends State<AcademicYearsPage> {
  static const String _endpoint = '/api/academic-years';

  late final Dio _dio;
  final TextEditingController _searchController = TextEditingController();

  List<AcademicYear> _items = [];
  bool _isLoading = true;
  String? _errorMessage;
  bool? _activeFilter; // null = Semua, true = Aktif, false = Nonaktif

  @override
  void initState() {
    super.initState();
    final token = dotenv.maybeGet('API_TOKEN') ?? '';
    _dio =
        widget.dio ??
        Dio(
          BaseOptions(
            baseUrl: dotenv.get('API_BASE_URL'),
            validateStatus: (status) => status != null,
            headers: {
              'Accept': 'application/json',
              if (token.isNotEmpty) 'Authorization': 'Bearer $token',
            },
          ),
        );
    _fetchAcademicYears();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchAcademicYears() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final queryParams = <String, dynamic>{
        'per_page': 50,
        if (_searchController.text.trim().isNotEmpty)
          'search': _searchController.text.trim(),
        if (_activeFilter != null) 'is_active': _activeFilter,
      };

      final response = await _dio.get<Object?>(
        _endpoint,
        queryParameters: queryParams,
      );
      _ensureSuccess(response);

      var rawData = response.data;
      if (rawData is Map && rawData.containsKey('data')) {
        rawData = rawData['data'];
      }
      if (rawData is! List) {
        throw const FormatException(
          'Respons daftar tahun ajaran harus berupa array JSON.',
        );
      }

      final parsed = rawData.map((item) {
        if (item is! Map) {
          throw const FormatException('Item tahun ajaran tidak valid.');
        }
        return AcademicYear.fromJson(Map<String, dynamic>.from(item));
      }).toList();

      if (!mounted) return;
      setState(() {
        _items = parsed;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _ensureSuccess(Response<Object?> response) {
    final code = response.statusCode ?? 0;
    if (code >= 200 && code < 300) return;

    final data = response.data;
    if (data is Map) {
      if (data['errors'] is Map) {
        final errors = data['errors'] as Map;
        for (final value in errors.values) {
          if (value is List && value.isNotEmpty) {
            throw Exception(value.first.toString());
          }
        }
      }
      if (data['message'] is String && (data['message'] as String).isNotEmpty) {
        throw Exception(data['message'] as String);
      }
    }
    throw Exception('Permintaan gagal (HTTP $code).');
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return dateOnly(date) ?? '-';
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

  Future<void> _openFormDialog({AcademicYear? existing}) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: existing?.name ?? '');
    DateTime? dateStart = existing?.dateStart;
    DateTime? dateEnd = existing?.dateEnd;
    bool isActive = existing?.isActive ?? false;
    bool isSubmitting = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> pickDate({required bool isStart}) async {
              final initial = isStart
                  ? (dateStart ?? DateTime.now())
                  : (dateEnd ?? dateStart ?? DateTime.now());
              final picked = await showDatePicker(
                context: context,
                initialDate: initial,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                setDialogState(() {
                  if (isStart) {
                    dateStart = picked;
                  } else {
                    dateEnd = picked;
                  }
                });
              }
            }

            Future<void> submit() async {
              if (!formKey.currentState!.validate()) return;
              if (dateStart != null &&
                  dateEnd != null &&
                  dateEnd!.isBefore(dateStart!)) {
                _showSnackBar(
                  'Tanggal selesai tidak boleh lebih awal dari tanggal mulai.',
                  isError: true,
                );
                return;
              }

              setDialogState(() => isSubmitting = true);
              try {
                final payload = <String, dynamic>{
                  'name': nameController.text.trim(),
                  'date_start': dateOnly(dateStart),
                  'date_end': dateOnly(dateEnd),
                  'is_active': isActive,
                };

                Response<Object?> response;
                if (existing == null) {
                  response = await _dio.post<Object?>(_endpoint, data: payload);
                } else {
                  response = await _dio.patch<Object?>(
                    '$_endpoint/${existing.id}',
                    data: payload,
                  );
                }
                _ensureSuccess(response);

                if (dialogContext.mounted) Navigator.of(dialogContext).pop();
                _showSnackBar(
                  existing == null
                      ? 'Tahun ajaran berhasil ditambahkan.'
                      : 'Tahun ajaran berhasil diperbarui.',
                );
                await _fetchAcademicYears();
              } catch (e) {
                setDialogState(() => isSubmitting = false);
                _showSnackBar(
                  e.toString().replaceFirst('Exception: ', ''),
                  isError: true,
                );
              }
            }

            return AlertDialog(
              title: Text(
                existing == null ? 'Tambah Tahun Ajaran' : 'Edit Tahun Ajaran',
              ),
              content: SizedBox(
                width: 420,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Nama Tahun Ajaran *',
                            hintText: 'Contoh: 2026/2027',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Nama tahun ajaran wajib diisi';
                            }
                            if (value.trim().length > 255) {
                              return 'Maksimal 255 karakter';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: isSubmitting
                                    ? null
                                    : () => pickDate(isStart: true),
                                icon: const Icon(Icons.event_available),
                                label: Text(
                                  dateStart == null
                                      ? 'Tanggal Mulai'
                                      : 'Mulai: ${_formatDate(dateStart)}',
                                ),
                              ),
                            ),
                            if (dateStart != null)
                              IconButton(
                                tooltip: 'Hapus tanggal mulai',
                                onPressed: isSubmitting
                                    ? null
                                    : () =>
                                          setDialogState(() => dateStart = null),
                                icon: const Icon(Icons.clear, size: 18),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: isSubmitting
                                    ? null
                                    : () => pickDate(isStart: false),
                                icon: const Icon(Icons.event_busy),
                                label: Text(
                                  dateEnd == null
                                      ? 'Tanggal Selesai'
                                      : 'Selesai: ${_formatDate(dateEnd)}',
                                ),
                              ),
                            ),
                            if (dateEnd != null)
                              IconButton(
                                tooltip: 'Hapus tanggal selesai',
                                onPressed: isSubmitting
                                    ? null
                                    : () => setDialogState(() => dateEnd = null),
                                icon: const Icon(Icons.clear, size: 18),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Status Aktif'),
                          subtitle: const Text(
                            'Jadikan sebagai tahun ajaran aktif saat ini',
                          ),
                          value: isActive,
                          onChanged: isSubmitting
                              ? null
                              : (val) => setDialogState(() => isActive = val),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: isSubmitting ? null : submit,
                  child: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(existing == null ? 'Simpan' : 'Perbarui'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _activateAcademicYear(AcademicYear item) async {
    try {
      var response = await _dio.patch<Object?>(
        '$_endpoint/${item.id}/activate',
      );
      if (response.statusCode == 405) {
        response = await _dio.post<Object?>(
          '$_endpoint/${item.id}/activate',
        );
      }
      _ensureSuccess(response);
      _showSnackBar('Tahun ajaran ${item.name} berhasil diaktifkan.');
      await _fetchAcademicYears();
    } catch (e) {
      _showSnackBar(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    }
  }

  Future<void> _confirmDelete(AcademicYear item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Tahun Ajaran'),
        content: Text(
          'Yakin ingin menghapus tahun ajaran "${item.name}"? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final response = await _dio.delete<Object?>('$_endpoint/${item.id}');
      _ensureSuccess(response);
      _showSnackBar('Tahun ajaran ${item.name} berhasil dihapus.');
      await _fetchAcademicYears();
    } catch (e) {
      _showSnackBar(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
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
          // Header
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tahun Ajaran',
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Kelola periode tahun ajaran aktif dan arsip akademik.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Muat ulang',
                onPressed: _isLoading ? null : _fetchAcademicYears,
                icon: const Icon(Icons.refresh),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: () => _openFormDialog(),
                icon: const Icon(Icons.add),
                label: const Text('Tambah'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Filter & Pencarian
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 280,
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Cari tahun ajaran (mis. 2026/2027)...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _fetchAcademicYears();
                            },
                          )
                        : null,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  onSubmitted: (_) => _fetchAcademicYears(),
                ),
              ),
              ChoiceChip(
                label: const Text('Semua'),
                selected: _activeFilter == null,
                onSelected: (_) {
                  setState(() => _activeFilter = null);
                  _fetchAcademicYears();
                },
              ),
              ChoiceChip(
                label: const Text('Aktif'),
                selected: _activeFilter == true,
                onSelected: (_) {
                  setState(() => _activeFilter = true);
                  _fetchAcademicYears();
                },
              ),
              ChoiceChip(
                label: const Text('Nonaktif'),
                selected: _activeFilter == false,
                onSelected: (_) {
                  setState(() => _activeFilter = false);
                  _fetchAcademicYears();
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Daftar Konten
          Expanded(
            child: _buildBody(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: 12),
                Text(
                  'Gagal memuat data tahun ajaran',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _fetchAcademicYears,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_items.isEmpty) {
      return Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_month_outlined,
                  size: 48,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 12),
                Text(
                  'Belum ada data tahun ajaran',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Klik tombol "Tambah" untuk membuat periode tahun ajaran baru.',
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      itemCount: _items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = _items[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: item.isActive
                  ? theme.colorScheme.primaryContainer
                  : theme.colorScheme.surfaceContainerHighest,
              child: Icon(
                item.isActive ? Icons.check_circle : Icons.calendar_today,
                color: item.isActive
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            title: Row(
              children: [
                Text(
                  item.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(
                    item.isActive ? 'Aktif' : 'Nonaktif',
                    style: TextStyle(
                      fontSize: 12,
                      color: item.isActive
                          ? theme.colorScheme.onPrimaryContainer
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  backgroundColor: item.isActive
                      ? theme.colorScheme.primaryContainer
                      : theme.colorScheme.surfaceContainerHighest,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Periode: ${_formatDate(item.dateStart)} s/d ${_formatDate(item.dateEnd)}',
              ),
            ),
            trailing: Wrap(
              spacing: 4,
              children: [
                if (!item.isActive)
                  OutlinedButton.icon(
                    onPressed: () => _activateAcademicYear(item),
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text('Aktifkan'),
                  ),
                IconButton(
                  tooltip: 'Edit',
                  onPressed: () => _openFormDialog(existing: item),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Hapus',
                  onPressed: () => _confirmDelete(item),
                  icon: Icon(
                    Icons.delete_outline,
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
// END TASK task-03-academic-year