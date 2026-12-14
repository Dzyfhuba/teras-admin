import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teras_admin/features/employees/data/models/employee.dart';
import 'package:teras_admin/features/shared/data/parsers/api_model_parsers.dart';

// BEGIN TASK task-09-employee-crud
// Prompt: Implement employee CRUD UI here only; use the shared model and openapi.yaml.

/// Mapping nilai kategori API (key) ke label tampilan Indonesia.
const Map<String, String> _employeeCategories = {
  'guru': 'Guru',
  'tendik': 'Tendik',
  'non-satmikal': 'Non-Satmikal',
};

const List<String> _employeeGenders = ['Laki-laki', 'Perempuan'];

/// Halaman utama CRUD Data Guru & Pegawai (`task-09-employee-crud`).
/// Parameter opsional [dio] disediakan agar mudah disuntikkan saat pengujian.
class EmployeeDataPage extends StatefulWidget {
  const EmployeeDataPage({this.dio, super.key});

  final Dio? dio;

  @override
  State<EmployeeDataPage> createState() => _EmployeeDataPageState();
}

class _EmployeeDataPageState extends State<EmployeeDataPage> {
  late final _EmployeeApiClient _apiClient = _EmployeeApiClient(dio: widget.dio);
  final TextEditingController _searchController = TextEditingController();
  // Menyimpan ID pegawai yang switch aktif/nonaktifnya sedang diproses agar tidak double-tap.
  final Set<int> _togglingIds = <int>{};

  Timer? _searchDebounce;
  List<Employee> _employees = const [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  String _searchQuery = '';
  String? _selectedCategory;
  bool? _selectedIsActive;
  bool? _selectedHasUser;

  int _currentPage = 1;
  int _lastPage = 1;
  int _perPage = 15;
  int _total = 0;

  bool get _hasActiveFilters =>
      _searchQuery.isNotEmpty ||
      _selectedCategory != null ||
      _selectedIsActive != null ||
      _selectedHasUser != null;

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  /// Mengambil daftar pegawai dari server sesuai filter & halaman aktif.
  Future<void> _loadEmployees({int? page}) async {
    final targetPage = page ?? _currentPage;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _apiClient.listEmployees(
        page: targetPage,
        perPage: _perPage,
        search: _searchQuery,
        category: _selectedCategory,
        isActive: _selectedIsActive,
        hasUser: _selectedHasUser,
      );
      if (!mounted) return;
      setState(() {
        _employees = result.items;
        _currentPage = result.currentPage;
        _lastPage = result.lastPage < 1 ? 1 : result.lastPage;
        _perPage = result.perPage;
        _total = result.total;
        _isLoading = false;
      });
    } on _EmployeeApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.message;
        _isLoading = false;
      });
    } on FormatException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.message;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat data guru dan pegawai: $error';
        _isLoading = false;
      });
    }
  }

  /// Menunda request pencarian 350ms saat mengetik agar tidak membanjiri API.
  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      final trimmed = value.trim();
      if (trimmed == _searchQuery) return;
      setState(() {
        _searchQuery = trimmed;
        _currentPage = 1;
      });
      _loadEmployees(page: 1);
    });
  }

  void _applySearchNow() {
    _searchDebounce?.cancel();
    setState(() {
      _searchQuery = _searchController.text.trim();
      _currentPage = 1;
    });
    _loadEmployees(page: 1);
  }

  void _resetFilters() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedCategory = null;
      _selectedIsActive = null;
      _selectedHasUser = null;
      _currentPage = 1;
    });
    _loadEmployees(page: 1);
  }

  void _showSnackBar(String message, {bool isError = false}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  Future<void> _openCreateDialog() async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _EmployeeFormDialog(
        onSubmit: _apiClient.createEmployee,
      ),
    );
    if (saved == true && mounted) {
      _showSnackBar('Data guru/pegawai berhasil ditambahkan.');
      await _loadEmployees(page: 1);
    }
  }

  Future<void> _openEditDialog(Employee employee) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _EmployeeFormDialog(
        employee: employee,
        onSubmit: (payload) => _apiClient.updateEmployee(employee.id, payload),
      ),
    );
    if (saved == true && mounted) {
      _showSnackBar('Data guru/pegawai berhasil diperbarui.');
      await _loadEmployees();
    }
  }

  Future<void> _openAccountDialog(Employee employee) async {
    final updated = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _EmployeeAccountDialog(
        employee: employee,
        onSaveUserId: (userId) =>
            _apiClient.updateEmployee(employee.id, {'user_id': userId}),
      ),
    );
    if (updated == true && mounted) {
      _showSnackBar('Status akun terkait berhasil diperbarui.');
      await _loadEmployees();
    }
  }

  Future<void> _openDetailDialog(Employee employee) async {
    final action = await showDialog<_DetailAction>(
      context: context,
      builder: (context) => _EmployeeDetailDialog(
        initialEmployee: employee,
        fetchDetail: () => _apiClient.getEmployee(employee.id),
      ),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case _DetailAction.edit:
        await _openEditDialog(employee);
      case _DetailAction.manageAccount:
        await _openAccountDialog(employee);
      case _DetailAction.delete:
        await _confirmAndDelete(employee);
    }
  }

  /// Mengubah status aktif pegawai langsung dari kartu daftar via PATCH parsial.
  Future<void> _toggleActiveStatus(Employee employee, bool nextValue) async {
    if (_togglingIds.contains(employee.id)) return;
    setState(() => _togglingIds.add(employee.id));

    try {
      final updated = await _apiClient.updateEmployee(employee.id, {
        'is_active': nextValue,
      });
      if (!mounted) return;
      setState(() {
        _employees = _employees
            .map((item) => item.id == employee.id ? updated : item)
            .toList();
      });
      _showSnackBar(
        '${_formatDisplayName(updated)} ${updated.isActive ? 'diaktifkan' : 'dinonaktifkan'}.',
      );
    } on _EmployeeApiException catch (error) {
      if (mounted) _showSnackBar(error.message, isError: true);
    } catch (error) {
      if (mounted) {
        _showSnackBar('Gagal memperbarui status aktif: $error', isError: true);
      }
    } finally {
      if (mounted) setState(() => _togglingIds.remove(employee.id));
    }
  }

  /// Menampilkan dialog konfirmasi lalu menghapus pegawai via DELETE /api/employees/{id}.
  Future<void> _confirmAndDelete(Employee employee) async {
    final displayName = _formatDisplayName(employee);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Data Guru/Pegawai'),
        content: Text(
          'Yakin ingin menghapus data "$displayName"? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isSubmitting = true);
    try {
      await _apiClient.deleteEmployee(employee.id);
      if (!mounted) return;
      _showSnackBar('Data "$displayName" berhasil dihapus.');
      // Jika item terakhir pada halaman > 1 dihapus, mundur satu halaman agar tidak kosong.
      final nextPage =
          _employees.length == 1 && _currentPage > 1 ? _currentPage - 1 : _currentPage;
      await _loadEmployees(page: nextPage);
    } on _EmployeeApiException catch (error) {
      if (mounted) _showSnackBar(error.message, isError: true);
    } catch (error) {
      if (mounted) _showSnackBar('Gagal menghapus data: $error', isError: true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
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
              _buildHeader(isMobile),
              const SizedBox(height: 16),
              _buildFilterPanel(isMobile),
              if (_isSubmitting) ...[
                const SizedBox(height: 8),
                const LinearProgressIndicator(),
              ],
              const SizedBox(height: 16),
              Expanded(child: _buildBody(isMobile)),
              const SizedBox(height: 12),
              _buildPaginationBar(isMobile),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(bool isMobile) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                'Data Guru & Pegawai',
                style: isMobile
                    ? theme.textTheme.headlineSmall
                    : theme.textTheme.headlineMedium,
              ),
            ),
            const SizedBox(width: 10),
            _PillBadge(
              label: _isLoading ? 'Memuat...' : '$_total data',
              backgroundColor: theme.colorScheme.secondaryContainer,
              foregroundColor: theme.colorScheme.onSecondaryContainer,
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton.icon(
              onPressed: _isLoading || _isSubmitting ? null : _loadEmployees,
              icon: const Icon(Icons.refresh),
              label: const Text('Muat Ulang'),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: _isSubmitting ? null : _openCreateDialog,
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Tambah'),
            ),
          ],
        ),
      ],
    );
  }

  /// Panel pencarian dan filter (kategori, status aktif, status akun).
  Widget _buildFilterPanel(bool isMobile) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: isMobile ? double.infinity : 300,
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                onSubmitted: (_) => _applySearchNow(),
                decoration: InputDecoration(
                  labelText: 'Cari guru / pegawai',
                  hintText: 'Nama, NIK, NIP, NUPTK, NIY, jabatan...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon:
                      _searchController.text.isNotEmpty || _searchQuery.isNotEmpty
                          ? IconButton(
                              tooltip: 'Bersihkan pencarian',
                              onPressed: () {
                                _searchController.clear();
                                _applySearchNow();
                              },
                              icon: const Icon(Icons.clear),
                            )
                          : null,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            SizedBox(
              width: isMobile ? double.infinity : 190,
              child: _FilterDropdown<String?>(
                label: 'Kategori',
                value: _selectedCategory,
                items: [
                  const DropdownMenuItem(value: null, child: Text('Semua Kategori')),
                  ..._employeeCategories.entries.map(
                    (e) => DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value;
                    _currentPage = 1;
                  });
                  _loadEmployees(page: 1);
                },
              ),
            ),
            SizedBox(
              width: isMobile ? double.infinity : 170,
              child: _FilterDropdown<bool?>(
                label: 'Status Keaktifan',
                value: _selectedIsActive,
                items: const [
                  DropdownMenuItem(value: null, child: Text('Semua Status')),
                  DropdownMenuItem(value: true, child: Text('Aktif')),
                  DropdownMenuItem(value: false, child: Text('Nonaktif')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedIsActive = value;
                    _currentPage = 1;
                  });
                  _loadEmployees(page: 1);
                },
              ),
            ),
            SizedBox(
              width: isMobile ? double.infinity : 190,
              child: _FilterDropdown<bool?>(
                label: 'Status Akun',
                value: _selectedHasUser,
                items: const [
                  DropdownMenuItem(value: null, child: Text('Semua Akun')),
                  DropdownMenuItem(value: true, child: Text('Terhubung Akun')),
                  DropdownMenuItem(value: false, child: Text('Belum Ada Akun')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedHasUser = value;
                    _currentPage = 1;
                  });
                  _loadEmployees(page: 1);
                },
              ),
            ),
            if (_hasActiveFilters)
              TextButton.icon(
                onPressed: _resetFilters,
                icon: const Icon(Icons.filter_alt_off_outlined),
                label: const Text('Reset Filter'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(bool isMobile) {
    final theme = Theme.of(context);
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Memuat daftar guru dan pegawai...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return _StateMessageCard(
        icon: Icon(Icons.error_outline, size: 40, color: theme.colorScheme.error),
        title: 'Gagal memuat data',
        message: _errorMessage!,
        actions: [
          FilledButton.icon(
            onPressed: _loadEmployees,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
          ),
        ],
      );
    }

    if (_employees.isEmpty) {
      return _StateMessageCard(
        icon: const Icon(Icons.people_outline, size: 42),
        title: _hasActiveFilters
            ? 'Tidak ada data yang cocok'
            : 'Belum ada data guru atau pegawai',
        message: _hasActiveFilters
            ? 'Ubah kata kunci pencarian atau reset filter untuk melihat data lainnya.'
            : 'Tambahkan data guru atau tenaga kependidikan baru melalui tombol Tambah.',
        actions: [
          if (_hasActiveFilters)
            OutlinedButton.icon(
              onPressed: _resetFilters,
              icon: const Icon(Icons.filter_alt_off_outlined),
              label: const Text('Reset Filter'),
            ),
          FilledButton.icon(
            onPressed: _openCreateDialog,
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Tambah Data'),
          ),
        ],
      );
    }

    return ListView.separated(
      itemCount: _employees.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) =>
          _buildEmployeeCard(_employees[index], isMobile),
    );
  }

  /// Membangun kartu satu pegawai dengan layout responsif mobile vs desktop.
  Widget _buildEmployeeCard(Employee employee, bool isMobile) {
    final theme = Theme.of(context);
    final displayName = _formatDisplayName(employee);
    final categoryLabel = _employeeCategories[employee.category] ?? 'Belum diatur';
    final hasUser = employee.userId != null;
    final isToggling = _togglingIds.contains(employee.id);
    final identityText = _buildPrimaryIdentityText(employee);
    final subtitleParts = <String>[
      if (employee.jabatan?.trim().isNotEmpty ?? false) employee.jabatan!.trim(),
      ?identityText,
      if (employee.telepon?.trim().isNotEmpty ?? false) employee.telepon!.trim(),
    ];

    final avatar = CircleAvatar(
      backgroundColor: employee.isActive
          ? theme.colorScheme.primaryContainer
          : theme.colorScheme.surfaceContainerHighest,
      foregroundColor: employee.isActive
          ? theme.colorScheme.onPrimaryContainer
          : theme.colorScheme.onSurfaceVariant,
      child: Text(
        employee.namaLengkap.trim().isNotEmpty
            ? employee.namaLengkap.trim()[0].toUpperCase()
            : '?',
      ),
    );

    final badges = <Widget>[
      _PillBadge(
        label: categoryLabel,
        backgroundColor: theme.colorScheme.secondaryContainer,
        foregroundColor: theme.colorScheme.onSecondaryContainer,
      ),
      _PillBadge(
        icon: hasUser ? Icons.verified_user_outlined : Icons.person_off_outlined,
        label: hasUser ? 'Akun #${employee.userId}' : 'Belum ada akun',
        backgroundColor: hasUser
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.surfaceContainerHighest,
        foregroundColor: hasUser
            ? theme.colorScheme.onPrimaryContainer
            : theme.colorScheme.onSurfaceVariant,
        onTap: _isSubmitting ? null : () => _openAccountDialog(employee),
      ),
    ];

    final activeToggle = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          employee.isActive ? 'Aktif' : 'Nonaktif',
          style: theme.textTheme.labelMedium?.copyWith(
            color: employee.isActive
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 4),
        Switch(
          value: employee.isActive,
          onChanged: isToggling || _isSubmitting
              ? null
              : (value) => _toggleActiveStatus(employee, value),
        ),
      ],
    );

    final actionButtons = Wrap(
      spacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        IconButton(
          tooltip: 'Detail',
          onPressed: _isSubmitting ? null : () => _openDetailDialog(employee),
          icon: const Icon(Icons.visibility_outlined),
        ),
        IconButton(
          tooltip: 'Kelola Akun',
          onPressed: _isSubmitting ? null : () => _openAccountDialog(employee),
          icon: const Icon(Icons.manage_accounts_outlined),
        ),
        IconButton(
          tooltip: 'Edit',
          onPressed: _isSubmitting ? null : () => _openEditDialog(employee),
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          tooltip: 'Hapus',
          onPressed: _isSubmitting ? null : () => _confirmAndDelete(employee),
          icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
        ),
      ],
    );

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _openDetailDialog(employee),
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 12 : 16),
          child: isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        avatar,
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(displayName, style: theme.textTheme.titleMedium),
                              if (subtitleParts.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  subtitleParts.join(' • '),
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(spacing: 8, runSpacing: 8, children: badges),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [activeToggle, actionButtons],
                    ),
                  ],
                )
              : Row(
                  children: [
                    avatar,
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(displayName, style: theme.textTheme.titleMedium),
                              ...badges,
                            ],
                          ),
                          if (subtitleParts.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              subtitleParts.join(' • '),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    activeToggle,
                    const SizedBox(width: 8),
                    actionButtons,
                  ],
                ),
        ),
      ),
    );
  }

  /// Bar pagination di bawah daftar (mengatur per_page, sebelumnya, dan berikutnya).
  Widget _buildPaginationBar(bool isMobile) {
    final theme = Theme.of(context);
    final start = _total == 0 ? 0 : ((_currentPage - 1) * _perPage) + 1;
    final end = _total == 0
        ? 0
        : (start + _employees.length - 1).clamp(start, _total);

    final perPageSelector = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(isMobile ? 'Per hal:' : 'Per halaman:', style: theme.textTheme.bodySmall),
        const SizedBox(width: 6),
        DropdownButton<int>(
          value: _perPage,
          isDense: isMobile,
          underline: const SizedBox.shrink(),
          items: const [10, 15, 25, 50]
              .map((c) => DropdownMenuItem(value: c, child: Text('$c')))
              .toList(),
          onChanged: _isLoading
              ? null
              : (value) {
                  if (value == null || value == _perPage) return;
                  setState(() {
                    _perPage = value;
                    _currentPage = 1;
                  });
                  _loadEmployees(page: 1);
                },
        ),
      ],
    );

    final compactStyle = isMobile
        ? OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            visualDensity: VisualDensity.compact,
          )
        : null;

    final prevButton = OutlinedButton.icon(
      style: compactStyle,
      onPressed: _isLoading || _currentPage <= 1
          ? null
          : () => _loadEmployees(page: _currentPage - 1),
      icon: const Icon(Icons.chevron_left, size: 18),
      label: const Text('Sebelumnya'),
    );

    final nextButton = OutlinedButton.icon(
      style: compactStyle,
      iconAlignment: IconAlignment.end,
      onPressed: _isLoading || _currentPage >= _lastPage
          ? null
          : () => _loadEmployees(page: _currentPage + 1),
      icon: const Icon(Icons.chevron_right, size: 18),
      label: const Text('Berikutnya'),
    );

    return SizedBox(
      width: double.infinity,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 12 : 16,
            vertical: 10,
          ),
          child: isMobile
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _total == 0 ? '0 data' : '$start–$end dari $_total data',
                          style: theme.textTheme.bodySmall,
                        ),
                        perPageSelector,
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        prevButton,
                        Expanded(
                          child: Center(
                            child: Text(
                              '$_currentPage / $_lastPage',
                              style: theme.textTheme.labelLarge,
                            ),
                          ),
                        ),
                        nextButton,
                      ],
                    ),
                  ],
                )
              : Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      _total == 0
                          ? '0 data'
                          : 'Menampilkan $start–$end dari $_total data',
                      style: theme.textTheme.bodySmall,
                    ),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        perPageSelector,
                        prevButton,
                        Text(
                          'Halaman $_currentPage / $_lastPage',
                          style: theme.textTheme.labelLarge,
                        ),
                        nextButton,
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _PillBadge extends StatelessWidget {
  const _PillBadge({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.icon,
    this.onTap,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foregroundColor),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: foregroundColor),
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: content,
    );
  }
}

class _StateMessageCard extends StatelessWidget {
  const _StateMessageCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.actions,
  });

  final Widget icon;
  final String title;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                icon,
                const SizedBox(height: 12),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: actions,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterDropdown<T> extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          isExpanded: true,
          isDense: true,
          value: value,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

/// Pembungkus dialog responsif: full-screen di HP (<= 600px) dan AlertDialog di layar lebar.
class _ResponsiveModal extends StatelessWidget {
  const _ResponsiveModal({
    required this.title,
    required this.body,
    required this.actions,
    this.maxWidth = 560,
    this.disableClose = false,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final double maxWidth;
  final bool disableClose;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width <= 600) {
      return Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(
            title: Text(title),
            leading: IconButton(
              tooltip: 'Tutup',
              onPressed: disableClose ? null : () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: body,
            ),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                children: actions,
              ),
            ),
          ),
        ),
      );
    }

    return AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: maxWidth,
        child: SingleChildScrollView(child: body),
      ),
      actions: actions,
    );
  }
}

enum _DetailAction { edit, manageAccount, delete }

/// Dialog detail pegawai; menampilkan data awal lalu menyegarkan lewat GET /api/employees/{id}.
class _EmployeeDetailDialog extends StatefulWidget {
  const _EmployeeDetailDialog({
    required this.initialEmployee,
    required this.fetchDetail,
  });

  final Employee initialEmployee;
  final Future<Employee> Function() fetchDetail;

  @override
  State<_EmployeeDetailDialog> createState() => _EmployeeDetailDialogState();
}

class _EmployeeDetailDialogState extends State<_EmployeeDetailDialog> {
  late Employee _employee = widget.initialEmployee;
  bool _isRefreshing = true;
  String? _refreshError;

  @override
  void initState() {
    super.initState();
    _loadLatest();
  }

  Future<void> _loadLatest() async {
    try {
      final latest = await widget.fetchDetail();
      if (!mounted) return;
      setState(() {
        _employee = latest;
        _isRefreshing = false;
        _refreshError = null;
      });
    } on _EmployeeApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isRefreshing = false;
        _refreshError = error.message;
      });
    } catch (_) {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isNarrow = MediaQuery.sizeOf(context).width <= 600;
    final sections = <String, List<(String, String)>>{
      'Identitas & Kepegawaian': [
        ('Nama Lengkap', _formatDisplayName(_employee)),
        ('Kategori', _employeeCategories[_employee.category] ?? '-'),
        ('Jabatan', _valueOrDash(_employee.jabatan)),
        ('TMT Jabatan', _formatDate(_employee.tmtJabatan)),
        ('Status Keaktifan', _employee.isActive ? 'Aktif' : 'Nonaktif'),
      ],
      'Nomor Identitas': [
        ('NIK', _valueOrDash(_employee.nik)),
        ('NIP', _valueOrDash(_employee.nip)),
        ('NUPTK', _valueOrDash(_employee.nuptk)),
        ('NIY', _valueOrDash(_employee.niy)),
      ],
      'Data Pribadi & Kontak': [
        ('Jenis Kelamin', _valueOrDash(_employee.jenisKelamin)),
        ('Tempat Lahir', _valueOrDash(_employee.tempatLahir)),
        ('Tanggal Lahir', _formatDate(_employee.tanggalLahir)),
        ('Pendidikan Terakhir', _valueOrDash(_employee.pendidikanTerakhir)),
        ('Telepon', _valueOrDash(_employee.telepon)),
        ('Alamat', _valueOrDash(_employee.alamat)),
      ],
      'Status Akun Terkait': [
        (
          'Tautan Akun',
          _employee.userId != null
              ? 'Terhubung (User ID #${_employee.userId})'
              : 'Belum terhubung akun',
        ),
      ],
    };

    return _ResponsiveModal(
      title: 'Detail Guru & Pegawai',
      maxWidth: 520,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isRefreshing) const LinearProgressIndicator(),
          if (_refreshError != null) ...[
            const SizedBox(height: 8),
            Text(
              _refreshError!,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
            ),
          ],
          const SizedBox(height: 8),
          for (var i = 0; i < sections.length; i++) ...[
            if (i > 0) const Divider(height: 24),
            Text(
              sections.keys.elementAt(i),
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            for (final (label, value) in sections.values.elementAt(i))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 145,
                      child: Text(
                        label,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
                  ],
                ),
              ),
          ],
        ],
      ),
      actions: [
        TextButton.icon(
          onPressed: () => Navigator.of(context).pop(_DetailAction.delete),
          icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
          label: Text('Hapus', style: TextStyle(color: theme.colorScheme.error)),
        ),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).pop(_DetailAction.manageAccount),
          icon: const Icon(Icons.manage_accounts_outlined),
          label: Text(isNarrow ? 'Akun' : 'Kelola Akun'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).pop(_DetailAction.edit),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Edit'),
        ),
        if (!isNarrow)
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
      ],
    );
  }
}

/// Dialog khusus untuk menautkan, mengubah, atau melepas `user_id` akun pegawai.
class _EmployeeAccountDialog extends StatefulWidget {
  const _EmployeeAccountDialog({
    required this.employee,
    required this.onSaveUserId,
  });

  final Employee employee;
  final Future<Employee> Function(int? userId) onSaveUserId;

  @override
  State<_EmployeeAccountDialog> createState() => _EmployeeAccountDialogState();
}

class _EmployeeAccountDialogState extends State<_EmployeeAccountDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _userIdController = TextEditingController(
    text: widget.employee.userId?.toString() ?? '',
  );

  bool _isSaving = false;
  String? _serverError;
  String? _userIdError;

  @override
  void dispose() {
    _userIdController.dispose();
    super.dispose();
  }

  Future<void> _submit(int? targetUserId) async {
    setState(() {
      _isSaving = true;
      _serverError = null;
      _userIdError = null;
    });

    try {
      await widget.onSaveUserId(targetUserId);
      if (mounted) Navigator.of(context).pop(true);
    } on _EmployeeApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _userIdError = error.fieldErrors['user_id']?.join(' ');
        _serverError = _userIdError == null ? error.message : null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _serverError = 'Gagal memperbarui akun: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasLinked = widget.employee.userId != null;
    return AlertDialog(
      title: const Text('Kelola Status Akun'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _formatDisplayName(widget.employee),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              Text(
                hasLinked
                    ? 'Saat ini terhubung dengan User ID #${widget.employee.userId}.'
                    : 'Pegawai ini belum terhubung dengan akun pengguna.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              if (_serverError != null) ...[
                _ErrorBanner(message: _serverError!),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _userIdController,
                enabled: !_isSaving,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'User ID Akun',
                  hintText: 'Kosongkan untuk melepas tautan akun',
                  errorText: _userIdError,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) {
                  if (_userIdError != null) setState(() => _userIdError = null);
                },
                validator: _validateOptionalPositiveInt,
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (hasLinked)
          TextButton(
            onPressed: _isSaving ? null : () => _submit(null),
            child: const Text('Lepas Akun'),
          ),
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _isSaving
              ? null
              : () {
                  if (!_formKey.currentState!.validate()) return;
                  final text = _userIdController.text.trim();
                  _submit(text.isEmpty ? null : int.parse(text));
                },
          child: _isSaving ? const _SmallSpinner() : const Text('Simpan'),
        ),
      ],
    );
  }
}

/// Dialog form Tambah/Edit pegawai sesuai skema `EmployeeInput` & `EmployeePatch`.
class _EmployeeFormDialog extends StatefulWidget {
  const _EmployeeFormDialog({required this.onSubmit, this.employee});

  final Employee? employee;
  final Future<Employee> Function(Map<String, Object?> payload) onSubmit;

  @override
  State<_EmployeeFormDialog> createState() => _EmployeeFormDialogState();
}

class _EmployeeFormDialogState extends State<_EmployeeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers = {
    'nama_lengkap': TextEditingController(text: widget.employee?.namaLengkap ?? ''),
    'title_depan': TextEditingController(text: widget.employee?.titleDepan ?? ''),
    'title_belakang':
        TextEditingController(text: widget.employee?.titleBelakang ?? ''),
    'jabatan': TextEditingController(text: widget.employee?.jabatan ?? ''),
    'nik': TextEditingController(text: widget.employee?.nik ?? ''),
    'nip': TextEditingController(text: widget.employee?.nip ?? ''),
    'nuptk': TextEditingController(text: widget.employee?.nuptk ?? ''),
    'niy': TextEditingController(text: widget.employee?.niy ?? ''),
    'tempat_lahir': TextEditingController(text: widget.employee?.tempatLahir ?? ''),
    'pendidikan_terakhir':
        TextEditingController(text: widget.employee?.pendidikanTerakhir ?? ''),
    'telepon': TextEditingController(text: widget.employee?.telepon ?? ''),
    'alamat': TextEditingController(text: widget.employee?.alamat ?? ''),
    'user_id':
        TextEditingController(text: widget.employee?.userId?.toString() ?? ''),
  };

  late String? _category =
      _employeeCategories.containsKey(widget.employee?.category)
          ? widget.employee?.category
          : null;
  late String? _jenisKelamin =
      _employeeGenders.contains(widget.employee?.jenisKelamin)
          ? widget.employee?.jenisKelamin
          : null;
  late DateTime? _tanggalLahir = widget.employee?.tanggalLahir;
  late DateTime? _tmtJabatan = widget.employee?.tmtJabatan;
  late bool _isActive = widget.employee?.isActive ?? true;

  bool _isSaving = false;
  String? _generalError;
  Map<String, List<String>> _fieldErrors = const {};

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _fieldError(String key) {
    final errors = _fieldErrors[key];
    return errors == null || errors.isEmpty ? null : errors.join(' ');
  }

  void _clearFieldError(String key) {
    if (!_fieldErrors.containsKey(key)) return;
    setState(() {
      _fieldErrors = Map<String, List<String>>.from(_fieldErrors)..remove(key);
    });
  }

  // Mengirim nilai null pada field opsional yang dikosongkan agar nilai lama bisa dihapus saat edit.
  String? _nullIfEmpty(String key) {
    final trimmed = _controllers[key]!.text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<void> _pickDate(DateTime? current, ValueChanged<DateTime> onPicked) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime(now.year - 25, now.month, now.day),
      firstDate: DateTime(1940),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) onPicked(picked);
  }

  /// Memvalidasi form, mengirim payload ke API, dan memetakan error 422 ke kolom terkait.
  Future<void> _submit() async {
    setState(() {
      _generalError = null;
      _fieldErrors = const {};
    });
    if (!_formKey.currentState!.validate()) return;

    final userIdText = _controllers['user_id']!.text.trim();
    final payload = <String, Object?>{
      'user_id': userIdText.isEmpty ? null : int.parse(userIdText),
      'nama_lengkap': _controllers['nama_lengkap']!.text.trim(),
      'title_depan': _nullIfEmpty('title_depan'),
      'title_belakang': _nullIfEmpty('title_belakang'),
      'category': _category,
      'nik': _nullIfEmpty('nik'),
      'nip': _nullIfEmpty('nip'),
      'nuptk': _nullIfEmpty('nuptk'),
      'niy': _nullIfEmpty('niy'),
      'jenis_kelamin': _jenisKelamin,
      'tempat_lahir': _nullIfEmpty('tempat_lahir'),
      'tanggal_lahir': dateOnly(_tanggalLahir),
      'alamat': _nullIfEmpty('alamat'),
      'telepon': _nullIfEmpty('telepon'),
      'pendidikan_terakhir': _nullIfEmpty('pendidikan_terakhir'),
      'jabatan': _nullIfEmpty('jabatan'),
      'tmt_jabatan': dateOnly(_tmtJabatan),
      'is_active': _isActive,
    };

    setState(() => _isSaving = true);
    try {
      await widget.onSubmit(payload);
      if (mounted) Navigator.of(context).pop(true);
    } on _EmployeeApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _fieldErrors = error.fieldErrors;
        _generalError = error.message;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _generalError = 'Gagal menyimpan data: $error';
      });
    }
  }

  Widget _field(
    String key,
    String label, {
    String? hint,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    int minLines = 1,
    int maxLines = 1,
    FormFieldValidator<String>? validator,
  }) {
    return TextFormField(
      controller: _controllers[key],
      enabled: !_isSaving,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      minLines: minLines,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: _fieldError(key),
        border: const OutlineInputBorder(),
      ),
      onChanged: (_) => _clearFieldError(key),
      validator: validator,
    );
  }

  Widget _dropdown(
    String key,
    String label,
    String? value,
    List<DropdownMenuItem<String?>> items,
    ValueChanged<String?> onChanged,
  ) {
    return DropdownButtonFormField<String?>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        errorText: _fieldError(key),
        border: const OutlineInputBorder(),
      ),
      items: items,
      onChanged: _isSaving
          ? null
          : (selected) {
              onChanged(selected);
              _clearFieldError(key);
            },
    );
  }

  Widget _dateTile(
    String key,
    String label,
    DateTime? value,
    ValueChanged<DateTime?> onChanged,
  ) {
    return InkWell(
      onTap: _isSaving
          ? null
          : () => _pickDate(value, (date) {
                onChanged(date);
                _clearFieldError(key);
              }),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          errorText: _fieldError(key),
          border: const OutlineInputBorder(),
          suffixIcon: value != null && !_isSaving
              ? IconButton(
                  tooltip: 'Kosongkan tanggal',
                  onPressed: () {
                    onChanged(null);
                    _clearFieldError(key);
                  },
                  icon: const Icon(Icons.clear),
                )
              : const Icon(Icons.calendar_today_outlined),
        ),
        child: Text(
          value != null ? _formatDate(value) : 'Pilih tanggal',
          style: value != null
              ? Theme.of(context).textTheme.bodyLarge
              : Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
        ),
      ),
    );
  }

  Widget _pair(bool isNarrow, Widget first, Widget second) {
    if (isNarrow) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [first, const SizedBox(height: 12), second],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        const SizedBox(width: 12),
        Expanded(child: second),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.sizeOf(context).width <= 600;
    return _ResponsiveModal(
      title: widget.employee != null
          ? 'Edit Data Guru/Pegawai'
          : 'Tambah Guru/Pegawai',
      maxWidth: 620,
      disableClose: _isSaving,
      body: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_generalError != null) ...[
              _ErrorBanner(message: _generalError!),
              const SizedBox(height: 12),
            ],
            _field(
              'nama_lengkap',
              'Nama Lengkap *',
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Nama lengkap wajib diisi.' : null,
            ),
            const SizedBox(height: 12),
            _pair(
              isNarrow,
              _field('title_depan', 'Gelar Depan', hint: 'Contoh: Drs.'),
              _field('title_belakang', 'Gelar Belakang', hint: 'Contoh: S.Pd., M.Pd.'),
            ),
            const SizedBox(height: 12),
            _pair(
              isNarrow,
              _dropdown(
                'category',
                'Kategori',
                _category,
                [
                  const DropdownMenuItem(value: null, child: Text('Pilih kategori')),
                  ..._employeeCategories.entries.map(
                    (e) => DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ),
                ],
                (v) => setState(() => _category = v),
              ),
              _dropdown(
                'jenis_kelamin',
                'Jenis Kelamin',
                _jenisKelamin,
                [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('Pilih jenis kelamin'),
                  ),
                  ..._employeeGenders.map(
                    (g) => DropdownMenuItem(value: g, child: Text(g)),
                  ),
                ],
                (v) => setState(() => _jenisKelamin = v),
              ),
            ),
            const SizedBox(height: 12),
            _pair(
              isNarrow,
              _field('jabatan', 'Jabatan'),
              _dateTile(
                'tmt_jabatan',
                'TMT Jabatan',
                _tmtJabatan,
                (d) => setState(() => _tmtJabatan = d),
              ),
            ),
            const SizedBox(height: 12),
            _pair(isNarrow, _field('nik', 'NIK'), _field('nip', 'NIP')),
            const SizedBox(height: 12),
            _pair(isNarrow, _field('nuptk', 'NUPTK'), _field('niy', 'NIY')),
            const SizedBox(height: 12),
            _pair(
              isNarrow,
              _field('tempat_lahir', 'Tempat Lahir'),
              _dateTile(
                'tanggal_lahir',
                'Tanggal Lahir',
                _tanggalLahir,
                (d) => setState(() => _tanggalLahir = d),
              ),
            ),
            const SizedBox(height: 12),
            _pair(
              isNarrow,
              _field('pendidikan_terakhir', 'Pendidikan Terakhir'),
              _field('telepon', 'Telepon', keyboardType: TextInputType.phone),
            ),
            const SizedBox(height: 12),
            _field('alamat', 'Alamat', minLines: 2, maxLines: 3),
            const SizedBox(height: 12),
            _field(
              'user_id',
              'User ID Akun (Opsional)',
              hint: 'Isi ID akun pengguna jika sudah ada',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: _validateOptionalPositiveInt,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Status aktif'),
              subtitle: const Text('Menentukan apakah guru/pegawai aktif di sistem'),
              value: _isActive,
              onChanged:
                  _isSaving ? null : (v) => setState(() => _isActive = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _submit,
          child: _isSaving ? const _SmallSpinner() : const Text('Simpan'),
        ),
      ],
    );
  }
}

class _SmallSpinner extends StatelessWidget {
  const _SmallSpinner();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 18,
      height: 18,
      child: CircularProgressIndicator(strokeWidth: 2),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, size: 18, color: theme.colorScheme.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmployeePageResult {
  const _EmployeePageResult({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  final List<Employee> items;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
}

class _EmployeeApiException implements Exception {
  const _EmployeeApiException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;
  final Map<String, List<String>> fieldErrors;

  @override
  String toString() => message;
}

/// Client HTTP Dio untuk endpoint `/api/employees` sesuai kontrak `openapi.yaml`.
class _EmployeeApiClient {
  _EmployeeApiClient({Dio? dio}) : _injectedDio = dio;

  static const String _basePath = '/api/employees';
  final Dio? _injectedDio;
  Dio? _cachedDio;

  Dio _resolveDio() {
    if (_injectedDio != null) return _injectedDio;
    if (_cachedDio != null) return _cachedDio!;

    final baseUrl = _readEnv('API_BASE_URL').replaceFirst(RegExp(r'/+$'), '');
    final token = _readEnv('API_TOKEN');
    _cachedDio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
        // Membiarkan status 4xx/5xx masuk ke _throwIfError agar pesan Laravel/422 bisa diparsing rapi.
        validateStatus: (status) => status != null,
      ),
    );
    return _cachedDio!;
  }

  // Cek isInitialized agar widget test yang tidak memanggil dotenv.load() tidak melempar error.
  String _readEnv(String key) =>
      dotenv.isInitialized ? (dotenv.maybeGet(key)?.trim() ?? '') : '';

  Dio _readyDio() {
    final dio = _resolveDio();
    if (dio.options.baseUrl.trim().isEmpty) {
      throw const _EmployeeApiException(
        'API_BASE_URL belum diatur. Periksa file .env sebelum mengakses server.',
      );
    }
    return dio;
  }

  Future<T> _run<T>(Future<T> Function(Dio dio) action) async {
    try {
      return await action(_readyDio());
    } on DioException catch (error) {
      if (error.response != null) _throwIfError(error.response!);
      throw _EmployeeApiException(
        'Gagal terhubung ke server: ${error.message ?? error.type.name}',
      );
    }
  }

  Future<_EmployeePageResult> listEmployees({
    required int page,
    required int perPage,
    String? search,
    String? category,
    bool? isActive,
    bool? hasUser,
  }) {
    return _run((dio) async {
      final response = await dio.get<Object?>(
        _basePath,
        queryParameters: <String, Object?>{
          'page': page,
          'per_page': perPage,
          if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
          if (category != null && category.isNotEmpty) 'category': category,
          'is_active': ?isActive,
          'has_user': ?hasUser,
        },
      );
      _throwIfError(response);

      final body = response.data;
      if (body is! Map || body['data'] is! List) {
        throw const FormatException(
          'Respons daftar pegawai harus berupa object JSON dengan array "data".',
        );
      }

      final items = (body['data'] as List).map((item) {
        if (item is! Map) {
          throw const FormatException('Setiap item pegawai harus berupa object JSON.');
        }
        return Employee.fromJson(Map<String, dynamic>.from(item));
      }).toList();

      final rawMeta = body['meta'];
      if (rawMeta is Map) {
        final meta = Map<String, dynamic>.from(rawMeta);
        return _EmployeePageResult(
          items: items,
          currentPage: optionalInt(meta, 'current_page') ?? page,
          lastPage: optionalInt(meta, 'last_page') ?? 1,
          perPage: optionalInt(meta, 'per_page') ?? perPage,
          total: optionalInt(meta, 'total') ?? items.length,
        );
      }

      return _EmployeePageResult(
        items: items,
        currentPage: page,
        lastPage: 1,
        perPage: perPage,
        total: items.length,
      );
    });
  }

  Future<Employee> getEmployee(int id) => _run((dio) async {
    final response = await dio.get<Object?>('$_basePath/$id');
    _throwIfError(response);
    return _parseSingleEmployee(response.data);
  });

  Future<Employee> createEmployee(Map<String, Object?> payload) => _run((dio) async {
    final response = await dio.post<Object?>(_basePath, data: payload);
    _throwIfError(response);
    return _parseSingleEmployee(response.data);
  });

  Future<Employee> updateEmployee(int id, Map<String, Object?> payload) => _run((dio) async {
    final response = await dio.patch<Object?>('$_basePath/$id', data: payload);
    _throwIfError(response);
    return _parseSingleEmployee(response.data);
  });

  Future<void> deleteEmployee(int id) => _run((dio) async {
    final response = await dio.delete<Object?>('$_basePath/$id');
    _throwIfError(response);
  });

  Employee _parseSingleEmployee(Object? body) {
    if (body is! Map) {
      throw const FormatException('Respons pegawai harus berupa object JSON.');
    }
    final map = Map<String, dynamic>.from(body);
    if (map['data'] is Map) {
      return Employee.fromJson(Map<String, dynamic>.from(map['data'] as Map));
    }
    if (map.containsKey('id') && map.containsKey('nama_lengkap')) {
      return Employee.fromJson(map);
    }
    throw const FormatException('Field "data" pada respons pegawai tidak valid.');
  }

  /// Memeriksa status HTTP dan mengekstrak `message` serta `errors` (422) dari response API.
  void _throwIfError(Response<Object?> response) {
    final statusCode = response.statusCode;
    if (statusCode != null && statusCode >= 200 && statusCode < 300) return;

    final map = response.data is Map
        ? Map<String, dynamic>.from(response.data as Map)
        : null;
    final rawMessage = map?['message'];
    final messageFromBody = rawMessage is String && rawMessage.trim().isNotEmpty
        ? rawMessage.trim()
        : null;

    final fieldErrors = <String, List<String>>{};
    final rawErrors = map?['errors'];
    if (rawErrors is Map) {
      for (final entry in rawErrors.entries) {
        final value = entry.value;
        final messages = value is List
            ? value.whereType<String>().map((s) => s.trim()).where((s) => s.isNotEmpty).toList()
            : value is String && value.trim().isNotEmpty
                ? [value.trim()]
                : const <String>[];
        if (messages.isNotEmpty) fieldErrors[entry.key.toString()] = messages;
      }
    }

    final fallback = switch (statusCode) {
      401 => 'Token autentikasi tidak valid atau belum diatur (HTTP 401).',
      403 => 'Anda tidak memiliki hak akses untuk tindakan ini (HTTP 403).',
      404 => 'Data guru/pegawai tidak ditemukan (HTTP 404).',
      422 => 'Validasi gagal. Periksa kembali kolom yang ditandai.',
      _ => 'Permintaan gagal (HTTP ${statusCode ?? 'tidak diketahui'}).',
    };

    var finalMessage = messageFromBody ?? fallback;
    if (statusCode == 422 &&
        fieldErrors.isNotEmpty &&
        (messageFromBody == null || messageFromBody.toLowerCase() == 'validation failed')) {
      finalMessage = fieldErrors.values.first.first;
    }

    throw _EmployeeApiException(
      finalMessage,
      statusCode: statusCode,
      fieldErrors: fieldErrors,
    );
  }
}

String? _validateOptionalPositiveInt(String? value) {
  final trimmed = value?.trim() ?? '';
  if (trimmed.isEmpty) return null;
  final parsed = int.tryParse(trimmed);
  return parsed == null || parsed <= 0
      ? 'User ID harus berupa angka bulat positif.'
      : null;
}

/// Menggabungkan gelar depan, nama lengkap, dan gelar belakang untuk tampilan UI.
String _formatDisplayName(Employee employee) {
  final buffer = StringBuffer();
  if (employee.titleDepan?.trim().isNotEmpty ?? false) {
    buffer.write('${employee.titleDepan!.trim()} ');
  }
  buffer.write(employee.namaLengkap.trim());
  if (employee.titleBelakang?.trim().isNotEmpty ?? false) {
    buffer.write(', ${employee.titleBelakang!.trim()}');
  }
  return buffer.toString();
}

String? _buildPrimaryIdentityText(Employee employee) {
  final candidates = [
    ('NIP', employee.nip),
    ('NUPTK', employee.nuptk),
    ('NIY', employee.niy),
    ('NIK', employee.nik),
  ];
  for (final (label, value) in candidates) {
    if (value != null && value.trim().isNotEmpty) return '$label ${value.trim()}';
  }
  return null;
}

String _formatDate(DateTime? date) {
  if (date == null) return '-';
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

String _valueOrDash(String? value) =>
    value == null || value.trim().isEmpty ? '-' : value.trim();
// END TASK task-09-employee-crud
