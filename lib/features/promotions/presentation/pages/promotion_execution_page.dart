import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teras_admin/features/academic_years/data/models/academic_year.dart';
import 'package:teras_admin/features/promotions/data/models/promotion.dart';
import 'package:teras_admin/features/promotions/data/models/promotion_item.dart';
import 'package:teras_admin/features/sections/data/models/section.dart';

// BEGIN TASK task-11-promotion-execution
// Prompt: Implement promotion execution/history/undo UI here only; follow openapi.yaml.

/// Halaman eksekusi, riwayat, detail, dan pembatalan (undo) kenaikan kelas.
///
/// Seluruh pemanggilan API untuk task ini berada di file ini (kelas privat
/// `_PromotionExecutionApi`) supaya tidak mengubah file milik task lain.
/// Parameter [dio] bersifat opsional dan hanya dipakai untuk pengujian.
class PromotionExecutionPage extends StatefulWidget {
  const PromotionExecutionPage({this.dio, super.key});

  final Dio? dio;

  @override
  State<PromotionExecutionPage> createState() => _PromotionExecutionPageState();
}

class _PromotionExecutionPageState extends State<PromotionExecutionPage>
    with SingleTickerProviderStateMixin {
  static const int _tabHistory = 1;
  static const int _perPage = 10;
  static const int _finalGrade = 6;

  late final _PromotionExecutionApi _api = _PromotionExecutionApi(
    dio: widget.dio,
  );
  final TextEditingController _notesController = TextEditingController();
  late final TabController _tabController = TabController(
    length: 2,
    vsync: this,
  );

  // Data referensi untuk pilihan tahun ajaran dan rombel.
  List<AcademicYear> _years = const [];
  List<Section> _sections = const [];
  bool _isLoadingReferences = true;
  String? _referenceError;

  // Isian form eksekusi.
  int? _sourceYearId;
  int? _targetYearId;
  int? _sourceSectionId;
  int? _targetSectionId;
  String? _formError;
  bool _isExecuting = false;
  _PromotionDetail? _lastResult;

  // Riwayat kenaikan.
  List<Promotion> _history = const [];
  _PageMeta? _meta;
  int _page = 1;
  bool _isLoadingHistory = true;
  String? _historyError;
  int? _busyPromotionId;

  @override
  void initState() {
    super.initState();
    _loadReferences();
    _loadHistory(page: 1);
  }

  @override
  void dispose() {
    _notesController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Pemuatan data
  // ---------------------------------------------------------------------------

  Future<void> _loadReferences() async {
    setState(() {
      _isLoadingReferences = true;
      _referenceError = null;
    });
    try {
      final years = await _api.fetchAcademicYears();
      final sections = await _api.fetchSections();
      if (!mounted) return;
      setState(() {
        _years = years;
        _sections = sections;
        _isLoadingReferences = false;
        if (_sourceYearId == null) {
          for (final year in years) {
            if (year.isActive) {
              _sourceYearId = year.id;
              break;
            }
          }
        }
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingReferences = false;
        _referenceError = _describeError(error);
      });
    }
  }

  Future<void> _loadHistory({int? page}) async {
    final targetPage = page ?? _page;
    setState(() {
      _isLoadingHistory = true;
      _historyError = null;
    });
    try {
      final result = await _api.listPromotions(
        page: targetPage,
        perPage: _perPage,
      );
      if (!mounted) return;
      setState(() {
        _history = result.items;
        _meta = result.meta;
        _page = result.meta?.currentPage ?? targetPage;
        _isLoadingHistory = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingHistory = false;
        _historyError = _describeError(error);
      });
    }
  }

  // ---------------------------------------------------------------------------
  // Helper label dan lookup
  // ---------------------------------------------------------------------------

  String _yearName(int? id) {
    if (id == null) return '-';
    for (final year in _years) {
      if (year.id == id) return year.name;
    }
    return 'Tahun ajaran #$id';
  }

  Section? _sectionById(int? id) {
    if (id == null) return null;
    for (final section in _sections) {
      if (section.id == id) return section;
    }
    return null;
  }

  String _sectionLabel(int? id) {
    if (id == null) return '-';
    final section = _sectionById(id);
    if (section == null) return 'Rombel #$id';
    return 'Kelas ${section.grade} ${section.name}';
  }

  List<Section> _sectionsOfYear(int? yearId) {
    if (yearId == null) return const [];
    final result = _sections.where((s) => s.academicYearId == yearId).toList()
      ..sort((a, b) {
        final byGrade = a.grade.compareTo(b.grade);
        return byGrade != 0 ? byGrade : a.name.compareTo(b.name);
      });
    return result;
  }

  bool get _isFinalGradeSelected {
    final source = _sectionById(_sourceSectionId);
    return source != null && source.grade >= _finalGrade;
  }

  bool _canUndo(Promotion promotion) => promotion.status == 'processed';

  // ---------------------------------------------------------------------------
  // Validasi dan eksekusi
  // ---------------------------------------------------------------------------

  String? _validateForm() {
    if (_sourceYearId == null) return 'Pilih tahun ajaran sumber.';
    if (_targetYearId == null) return 'Pilih tahun ajaran tujuan.';
    if (_sourceYearId == _targetYearId) {
      return 'Tahun ajaran tujuan harus berbeda dari tahun ajaran sumber.';
    }
    final source = _sectionById(_sourceSectionId);
    if (source == null) return 'Pilih rombel sumber.';
    if (source.academicYearId != _sourceYearId) {
      return 'Rombel sumber bukan bagian dari tahun ajaran sumber.';
    }
    if (source.grade >= _finalGrade) return null;

    final expectedGrade = source.grade + 1;
    final target = _sectionById(_targetSectionId);
    if (target == null) {
      return 'Pilih rombel tujuan tingkat kelas $expectedGrade.';
    }
    if (target.academicYearId != _targetYearId) {
      return 'Rombel tujuan bukan bagian dari tahun ajaran tujuan.';
    }
    if (target.grade != expectedGrade) {
      return 'Rombel tujuan harus tingkat kelas $expectedGrade.';
    }
    return null;
  }

  Future<void> _startExecution() async {
    final error = _validateForm();
    if (error != null) {
      setState(() => _formError = error);
      return;
    }
    setState(() => _formError = null);

    final isFinal = _isFinalGradeSelected;
    final notes = _notesController.text.trim();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _ConfirmExecutionDialog(
        sourceYear: _yearName(_sourceYearId),
        sourceSection: _sectionLabel(_sourceSectionId),
        targetYear: _yearName(_targetYearId),
        targetSection: isFinal ? null : _sectionLabel(_targetSectionId),
        notes: notes.isEmpty ? null : notes,
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isExecuting = true);
    try {
      final result = await _api.execute(
        _ExecutionRequest(
          sourceAcademicYearId: _sourceYearId!,
          targetAcademicYearId: _targetYearId!,
          sourceSectionId: _sourceSectionId!,
          targetSectionId: isFinal ? null : _targetSectionId,
          notes: notes.isEmpty ? null : notes,
        ),
      );
      if (!mounted) return;
      setState(() {
        _isExecuting = false;
        _lastResult = result;
      });
      _showSnack(
        'Kenaikan kelas #${result.promotion.id} berhasil diproses.',
        actionLabel: 'Lihat riwayat',
        onAction: () => _tabController.animateTo(_tabHistory),
      );
      await _loadHistory(page: 1);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _isExecuting = false;
        _formError = _describeError(error);
      });
    }
  }

  // ---------------------------------------------------------------------------
  // Detail dan pembatalan
  // ---------------------------------------------------------------------------

  Future<void> _openDetail(int promotionId) async {
    final requestedUndo = await showDialog<Promotion>(
      context: context,
      builder: (context) => _PromotionDetailDialog(
        api: _api,
        promotionId: promotionId,
        yearName: _yearName,
        sectionLabel: _sectionLabel,
      ),
    );
    if (requestedUndo != null && mounted) {
      await _undoPromotion(requestedUndo);
    }
  }

  Future<void> _undoPromotion(Promotion promotion) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _ConfirmUndoDialog(
        promotionId: promotion.id,
        sourceYear: _yearName(promotion.sourceAcademicYearId),
        targetYear: _yearName(promotion.targetAcademicYearId),
        sourceSection: _sectionLabel(promotion.sourceSectionId),
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busyPromotionId = promotion.id);
    try {
      final result = await _api.undo(promotion.id);
      if (!mounted) return;
      setState(() {
        _busyPromotionId = null;
        final previous = _lastResult;
        if (previous != null && previous.promotion.id == promotion.id) {
          _lastResult = _PromotionDetail(
            result.promotion,
            result.items.isEmpty ? previous.items : result.items,
          );
        }
      });
      _showSnack('Kenaikan kelas #${promotion.id} berhasil dibatalkan.');
      await _loadHistory();
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _busyPromotionId = null);
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Pembatalan tidak dapat dilakukan'),
          content: Text(_describeError(error)),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Mengerti'),
            ),
          ],
        ),
      );
    }
  }

  void _showSnack(
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: actionLabel != null && onAction != null
            ? SnackBarAction(label: actionLabel, onPressed: onAction)
            : null,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Tampilan
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth <= 800;
        final padding = EdgeInsets.all(isMobile ? 12 : 24);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                padding.left,
                padding.top,
                padding.right,
                8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Eksekusi dan Riwayat Kenaikan',
                    style: textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Jalankan kenaikan kelas, lihat ringkasan hasilnya, dan '
                    'batalkan bila masih diizinkan oleh server.',
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Eksekusi'),
                Tab(text: 'Riwayat'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  SingleChildScrollView(
                    padding: padding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildExecutionCard(isMobile),
                        if (_lastResult != null) ...[
                          const SizedBox(height: 16),
                          _buildResultCard(_lastResult!),
                        ],
                      ],
                    ),
                  ),
                  SingleChildScrollView(
                    padding: padding,
                    child: _buildHistorySection(),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildExecutionCard(bool isMobile) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final isFinal = _isFinalGradeSelected;
    final source = _sectionById(_sourceSectionId);

    final sourceYearField = _yearDropdown(
      label: 'Tahun ajaran sumber',
      value: _sourceYearId,
      onChanged: (value) => setState(() {
        _sourceYearId = value;
        final section = _sectionById(_sourceSectionId);
        if (section != null && section.academicYearId != value) {
          _sourceSectionId = null;
          _targetSectionId = null;
        }
      }),
    );
    final targetYearField = _yearDropdown(
      label: 'Tahun ajaran tujuan',
      value: _targetYearId,
      onChanged: (value) => setState(() {
        _targetYearId = value;
        final section = _sectionById(_targetSectionId);
        if (section != null && section.academicYearId != value) {
          _targetSectionId = null;
        }
      }),
    );
    final sourceSectionField = _sectionDropdown(
      label: 'Rombel sumber',
      value: _sourceSectionId,
      sections: _sectionsOfYear(_sourceYearId),
      emptyHint: 'Pilih tahun ajaran sumber dulu',
      onChanged: (value) => setState(() {
        _sourceSectionId = value;
        _targetSectionId = null;
      }),
    );
    final targetSectionField = _sectionDropdown(
      label: 'Rombel tujuan',
      value: isFinal ? null : _targetSectionId,
      sections: _sectionsOfYear(_targetYearId)
          .where((s) => source == null || s.grade == source.grade + 1)
          .toList(),
      emptyHint: isFinal
          ? 'Tidak diperlukan, siswa kelas $_finalGrade lulus'
          : source == null
          ? 'Pilih rombel sumber dulu'
          : 'Pilih tahun ajaran tujuan dulu',
      enabled: !isFinal,
      onChanged: (value) => setState(() => _targetSectionId = value),
    );

    return Card(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Jalankan Kenaikan Kelas', style: textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Semua siswa aktif di rombel sumber diproses sekaligus: kelas '
              '1 sampai ${_finalGrade - 1} naik ke rombel tujuan dan kelas '
              '$_finalGrade lulus. Pilihan status per siswa (tinggal kelas, '
              'mutasi) ditentukan lewat halaman preview kenaikan.',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            if (_isLoadingReferences)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: LinearProgressIndicator(),
              )
            else if (_referenceError != null)
              _InlineMessage(
                message:
                    'Gagal memuat tahun ajaran dan rombel: $_referenceError',
                actionLabel: 'Muat ulang',
                onAction: _loadReferences,
              )
            else ...[
              _fieldPair(isMobile, sourceYearField, targetYearField),
              const SizedBox(height: 12),
              _fieldPair(isMobile, sourceSectionField, targetSectionField),
              const SizedBox(height: 12),
              TextField(
                controller: _notesController,
                enabled: !_isExecuting,
                maxLines: 2,
                maxLength: 1000,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                ),
              ),
            ],
            if (_formError != null) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _formError!,
                  style: TextStyle(color: scheme.onErrorContainer),
                ),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed:
                  (_isExecuting ||
                      _isLoadingReferences ||
                      _referenceError != null)
                  ? null
                  : _startExecution,
              icon: _isExecuting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.play_arrow),
              label: Text(_isExecuting ? 'Memproses...' : 'Jalankan kenaikan'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fieldPair(bool isMobile, Widget first, Widget second) {
    if (isMobile) {
      return Column(children: [first, const SizedBox(height: 12), second]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        const SizedBox(width: 16),
        Expanded(child: second),
      ],
    );
  }

  Widget _yearDropdown({
    required String label,
    required int? value,
    required ValueChanged<int?> onChanged,
  }) {
    final selected = _years.any((y) => y.id == value) ? value : null;
    return DropdownButtonFormField<int>(
      key: ValueKey('$label-$selected-${_years.length}'),
      initialValue: selected,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final year in _years)
          DropdownMenuItem<int>(
            value: year.id,
            child: Text(
              year.isActive ? '${year.name} (aktif)' : year.name,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: _isExecuting ? null : onChanged,
    );
  }

  Widget _sectionDropdown({
    required String label,
    required int? value,
    required List<Section> sections,
    required String emptyHint,
    required ValueChanged<int?> onChanged,
    bool enabled = true,
  }) {
    final selected = sections.any((s) => s.id == value) ? value : null;
    final isEnabled = enabled && !_isExecuting && sections.isNotEmpty;
    return DropdownButtonFormField<int>(
      key: ValueKey('$label-$selected-${sections.length}-$enabled'),
      initialValue: selected,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      hint: Text(
        sections.isEmpty ? emptyHint : 'Pilih rombel',
        overflow: TextOverflow.ellipsis,
      ),
      items: [
        for (final section in sections)
          DropdownMenuItem<int>(
            value: section.id,
            child: Text(
              'Kelas ${section.grade} ${section.name}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: isEnabled ? onChanged : null,
    );
  }

  Widget _buildResultCard(_PromotionDetail result) {
    final textTheme = Theme.of(context).textTheme;
    final promotion = result.promotion;
    final counts = _countByAction(result.items);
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
                    'Hasil Eksekusi Terakhir (#${promotion.id})',
                    style: textTheme.titleLarge,
                  ),
                ),
                _StatusChip(promotion.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${_yearName(promotion.sourceAcademicYearId)} '
              '(${_sectionLabel(promotion.sourceSectionId)}) '
              'ke ${_yearName(promotion.targetAcademicYearId)}',
            ),
            const SizedBox(height: 4),
            Text(
              'Diproses: ${_formatDateTime(promotion.processedAt)}'
              '${promotion.undoneAt != null ? ' · Dibatalkan: ${_formatDateTime(promotion.undoneAt)}' : ''}',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Text(
              'Ringkasan: ${result.items.length} siswa',
              style: textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            _ActionCountChips(counts),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _openDetail(promotion.id),
                  icon: const Icon(Icons.list_alt),
                  label: const Text('Lihat detail'),
                ),
                if (_canUndo(promotion))
                  FilledButton.tonalIcon(
                    onPressed: _busyPromotionId == promotion.id
                        ? null
                        : () => _undoPromotion(promotion),
                    icon: const Icon(Icons.undo),
                    label: const Text('Batalkan kenaikan'),
                  )
                else
                  Text(_undoHint(promotion), style: textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistorySection() {
    final textTheme = Theme.of(context).textTheme;
    final meta = _meta;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Riwayat Kenaikan', style: textTheme.titleLarge),
            ),
            IconButton(
              tooltip: 'Muat ulang riwayat',
              onPressed: _isLoadingHistory ? null : _loadHistory,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        Text(
          'Tombol Batalkan hanya tampil untuk batch berstatus Diproses. '
          'Server tetap menolak pembatalan bila siswa di rombel tujuan sudah '
          'berubah statusnya.',
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        if (_isLoadingHistory)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_historyError != null)
          _InlineMessage(
            message: 'Gagal memuat riwayat: $_historyError',
            actionLabel: 'Coba lagi',
            onAction: _loadHistory,
          )
        else if (_history.isEmpty)
          const Card(
            child: ListTile(
              leading: Icon(Icons.history),
              title: Text('Belum ada riwayat kenaikan kelas.'),
            ),
          )
        else ...[
          for (final promotion in _history)
            _HistoryTile(
              promotion: promotion,
              yearName: _yearName,
              sectionLabel: _sectionLabel,
              canUndo: _canUndo(promotion),
              undoHint: _undoHint(promotion),
              isBusy: _busyPromotionId == promotion.id,
              onDetail: () => _openDetail(promotion.id),
              onUndo: () => _undoPromotion(promotion),
            ),
          if (meta != null) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Halaman ${meta.currentPage} dari ${meta.lastPage} '
                  '· total ${meta.total}',
                  style: textTheme.bodySmall,
                ),
                OutlinedButton(
                  onPressed: meta.currentPage > 1
                      ? () => _loadHistory(page: meta.currentPage - 1)
                      : null,
                  child: const Text('Sebelumnya'),
                ),
                OutlinedButton(
                  onPressed: meta.currentPage < meta.lastPage
                      ? () => _loadHistory(page: meta.currentPage + 1)
                      : null,
                  child: const Text('Berikutnya'),
                ),
              ],
            ),
          ],
        ],
      ],
    );
  }

  String _undoHint(Promotion promotion) {
    switch (promotion.status) {
      case 'processed':
        return 'Dapat dibatalkan selama siswa di rombel tujuan belum berubah.';
      case 'undone':
        return 'Sudah dibatalkan pada ${_formatDateTime(promotion.undoneAt)}.';
      default:
        return 'Belum diproses, tidak ada yang bisa dibatalkan.';
    }
  }

  String _describeError(Object error) => _describeApiError(error);
}

// -----------------------------------------------------------------------------
// Dialog konfirmasi eksekusi
// -----------------------------------------------------------------------------

class _ConfirmExecutionDialog extends StatelessWidget {
  const _ConfirmExecutionDialog({
    required this.sourceYear,
    required this.sourceSection,
    required this.targetYear,
    required this.targetSection,
    required this.notes,
  });

  final String sourceYear;
  final String sourceSection;
  final String targetYear;
  final String? targetSection;
  final String? notes;

  @override
  Widget build(BuildContext context) {
    final isFinal = targetSection == null;
    return AlertDialog(
      title: const Text('Jalankan kenaikan kelas?'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SummaryRow('Dari', '$sourceYear · $sourceSection'),
              _SummaryRow(
                'Ke',
                isFinal
                    ? '$targetYear · lulus (tanpa rombel tujuan)'
                    : '$targetYear · $targetSection',
              ),
              if (notes != null) _SummaryRow('Catatan', notes!),
              const SizedBox(height: 12),
              Text(
                isFinal
                    ? 'Semua siswa aktif di rombel sumber akan diluluskan. '
                          'Status lama setiap siswa diubah menjadi lulus.'
                    : 'Semua siswa aktif di rombel sumber akan dinaikkan. '
                          'Status lama setiap siswa dinonaktifkan, lalu relasi '
                          'ke rombel tujuan dibuat sebagai aktif.',
              ),
              const SizedBox(height: 8),
              const Text(
                'Proses berjalan sebagai satu transaksi: jika gagal, tidak '
                'ada data yang berubah. Setelah selesai, kenaikan masih bisa '
                'dibatalkan dari riwayat selama siswa di rombel tujuan belum '
                'berubah statusnya.',
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Jalankan'),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Dialog konfirmasi undo
// -----------------------------------------------------------------------------

class _ConfirmUndoDialog extends StatelessWidget {
  const _ConfirmUndoDialog({
    required this.promotionId,
    required this.sourceYear,
    required this.targetYear,
    required this.sourceSection,
  });

  final int promotionId;
  final String sourceYear;
  final String targetYear;
  final String sourceSection;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Batalkan kenaikan #$promotionId?'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SummaryRow('Dari', '$sourceYear · $sourceSection'),
              _SummaryRow('Ke', targetYear),
              const SizedBox(height: 12),
              const Text(
                'Relasi siswa ke rombel tujuan yang dibuat oleh kenaikan ini '
                'akan dihapus, dan status lama setiap siswa dikembalikan '
                'seperti sebelum kenaikan.',
              ),
              const SizedBox(height: 8),
              const Text(
                'Server menolak pembatalan jika batch tidak lagi berstatus '
                'Diproses, atau jika siswa di rombel tujuan sudah berubah '
                'statusnya (misalnya dimutasi). Pembatalan hanya bisa '
                'dilakukan satu kali.',
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Kembali'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Batalkan kenaikan'),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Dialog detail promosi
// -----------------------------------------------------------------------------

class _PromotionDetailDialog extends StatefulWidget {
  const _PromotionDetailDialog({
    required this.api,
    required this.promotionId,
    required this.yearName,
    required this.sectionLabel,
  });

  final _PromotionExecutionApi api;
  final int promotionId;
  final String Function(int? id) yearName;
  final String Function(int? id) sectionLabel;

  @override
  State<_PromotionDetailDialog> createState() => _PromotionDetailDialogState();
}

class _PromotionDetailDialogState extends State<_PromotionDetailDialog> {
  _PromotionDetail? _detail;
  String? _error;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final detail = await widget.api.getPromotion(widget.promotionId);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _isLoading = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _describeApiError(error);
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final detail = _detail;
    return AlertDialog(
      title: Text('Detail kenaikan #${widget.promotionId}'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: _buildBody(context),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Tutup'),
        ),
        if (detail != null && detail.promotion.status == 'processed')
          FilledButton.tonalIcon(
            onPressed: () => Navigator.of(context).pop(detail.promotion),
            icon: const Icon(Icons.undo),
            label: const Text('Batalkan kenaikan'),
          ),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 120,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final error = _error;
    if (error != null) {
      return _InlineMessage(
        message: 'Gagal memuat detail: $error',
        actionLabel: 'Coba lagi',
        onAction: _load,
      );
    }
    final detail = _detail!;
    final promotion = detail.promotion;
    final textTheme = Theme.of(context).textTheme;
    final counts = _countByAction(detail.items);

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: _StatusChip(promotion.status),
          ),
          _SummaryRow(
            'Tahun sumber',
            widget.yearName(promotion.sourceAcademicYearId),
          ),
          _SummaryRow(
            'Tahun tujuan',
            widget.yearName(promotion.targetAcademicYearId),
          ),
          _SummaryRow(
            'Rombel sumber',
            widget.sectionLabel(promotion.sourceSectionId),
          ),
          if (promotion.targetSectionId != null)
            _SummaryRow(
              'Rombel tujuan',
              widget.sectionLabel(promotion.targetSectionId),
            ),
          _SummaryRow('Diproses', _formatDateTime(promotion.processedAt)),
          if (promotion.undoneAt != null)
            _SummaryRow('Dibatalkan', _formatDateTime(promotion.undoneAt)),
          if (promotion.notes != null && promotion.notes!.isNotEmpty)
            _SummaryRow('Catatan', promotion.notes!),
          const SizedBox(height: 12),
          Text(
            'Daftar siswa (${detail.items.length})',
            style: textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          if (detail.items.isEmpty)
            Text(
              'Server tidak mengirim daftar siswa untuk batch ini.',
              style: textTheme.bodySmall,
            )
          else ...[
            _ActionCountChips(counts),
            const SizedBox(height: 8),
            for (final item in detail.items)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Siswa #${item.studentId} · ${_actionLabel(item.action)}',
                ),
                subtitle: Text(
                  'Status: ${_statusLabel(item.status)}'
                  '${item.previousStatus != null ? ' · sebelumnya: ${_capitalize(item.previousStatus!)}' : ''}'
                  '${item.targetSectionId != null ? ' · tujuan: ${widget.sectionLabel(item.targetSectionId)}' : ''}',
                ),
              ),
          ],
          const SizedBox(height: 12),
          Text(
            promotion.status == 'processed'
                ? 'Batch ini masih dapat dibatalkan. Server akan menolak bila '
                      'siswa di rombel tujuan sudah berubah statusnya.'
                : promotion.status == 'undone'
                ? 'Batch ini sudah dibatalkan dan tidak dapat dibatalkan lagi.'
                : 'Batch ini belum diproses sehingga tidak ada yang bisa '
                      'dibatalkan.',
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Widget kecil
// -----------------------------------------------------------------------------

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.promotion,
    required this.yearName,
    required this.sectionLabel,
    required this.canUndo,
    required this.undoHint,
    required this.isBusy,
    required this.onDetail,
    required this.onUndo,
  });

  final Promotion promotion;
  final String Function(int? id) yearName;
  final String Function(int? id) sectionLabel;
  final bool canUndo;
  final String undoHint;
  final bool isBusy;
  final VoidCallback onDetail;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final target = promotion.targetSectionId;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '#${promotion.id} · '
                    '${yearName(promotion.sourceAcademicYearId)}'
                    ' ke ${yearName(promotion.targetAcademicYearId)}',
                    style: textTheme.titleSmall,
                  ),
                ),
                _StatusChip(promotion.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Rombel: ${sectionLabel(promotion.sourceSectionId)}'
              '${target != null ? ' ke ${sectionLabel(target)}' : ''}',
            ),
            Text(
              'Diproses: ${_formatDateTime(promotion.processedAt)}',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: onDetail,
                  icon: const Icon(Icons.list_alt),
                  label: const Text('Detail'),
                ),
                if (canUndo)
                  FilledButton.tonalIcon(
                    onPressed: isBusy ? null : onUndo,
                    icon: isBusy
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.undo),
                    label: const Text('Batalkan'),
                  )
                else
                  Text(undoHint, style: textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.status);

  final String status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (Color background, Color foreground) = switch (status) {
      'processed' => (scheme.primaryContainer, scheme.onPrimaryContainer),
      'undone' => (scheme.surfaceContainerHighest, scheme.onSurfaceVariant),
      _ => (scheme.tertiaryContainer, scheme.onTertiaryContainer),
    };
    return Chip(
      label: Text(_statusLabel(status)),
      backgroundColor: background,
      labelStyle: TextStyle(color: foreground),
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }
}

class _ActionCountChips extends StatelessWidget {
  const _ActionCountChips(this.counts);

  final Map<String, int> counts;

  @override
  Widget build(BuildContext context) {
    if (counts.isEmpty) {
      return Text(
        'Server tidak mengirim rincian siswa.',
        style: Theme.of(context).textTheme.bodySmall,
      );
    }
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final entry in counts.entries)
          Chip(
            label: Text('${_actionLabel(entry.key)}: ${entry.value}'),
            visualDensity: VisualDensity.compact,
          ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _InlineMessage extends StatelessWidget {
  const _InlineMessage({
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: TextStyle(color: scheme.onErrorContainer)),
          const SizedBox(height: 8),
          TextButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Helper format
// -----------------------------------------------------------------------------

String _two(int value) => value.toString().padLeft(2, '0');

String _formatDateTime(DateTime? value) {
  if (value == null) return '-';
  final local = value.toLocal();
  return '${_two(local.day)}/${_two(local.month)}/${local.year} '
      '${_two(local.hour)}:${_two(local.minute)}';
}

String _capitalize(String value) =>
    value.isEmpty ? value : value[0].toUpperCase() + value.substring(1);

String _actionLabel(String action) => switch (action) {
  'naik' => 'Naik kelas',
  'tinggal kelas' => 'Tinggal kelas',
  'lulus' => 'Lulus',
  'mutasi keluar' => 'Mutasi keluar',
  'mutasi masuk' => 'Mutasi masuk',
  _ => _capitalize(action),
};

String _statusLabel(String status) => switch (status) {
  'draft' => 'Draft',
  'pending' => 'Menunggu',
  'processed' => 'Diproses',
  'undone' => 'Dibatalkan',
  _ => _capitalize(status),
};

Map<String, int> _countByAction(List<PromotionItem> items) {
  final counts = <String, int>{};
  for (final item in items) {
    counts[item.action] = (counts[item.action] ?? 0) + 1;
  }
  return counts;
}

String _describeApiError(Object error) {
  if (error is _PromotionApiException) return error.message;
  if (error is DioException) {
    return 'Tidak dapat terhubung ke server. Periksa koneksi dan '
        'API_BASE_URL.';
  }
  if (error is FormatException) {
    return 'Respons server tidak sesuai kontrak: ${error.message}';
  }
  return 'Terjadi kesalahan: $error';
}

// -----------------------------------------------------------------------------
// Klien API khusus task ini
// -----------------------------------------------------------------------------

class _PromotionApiException implements Exception {
  const _PromotionApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class _PageMeta {
  const _PageMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
}

class _Paged<T> {
  const _Paged(this.items, this.meta);

  final List<T> items;
  final _PageMeta? meta;
}

class _PromotionDetail {
  const _PromotionDetail(this.promotion, this.items);

  final Promotion promotion;
  final List<PromotionItem> items;
}

class _ExecutionRequest {
  const _ExecutionRequest({
    required this.sourceAcademicYearId,
    required this.targetAcademicYearId,
    required this.sourceSectionId,
    this.targetSectionId,
    this.notes,
  });

  final int sourceAcademicYearId;
  final int targetAcademicYearId;
  final int sourceSectionId;
  final int? targetSectionId;
  final String? notes;

  Map<String, Object?> toJson() => {
    'source_academic_year_id': sourceAcademicYearId,
    'target_academic_year_id': targetAcademicYearId,
    'source_section_id': sourceSectionId,
    if (targetSectionId != null) 'target_section_id': targetSectionId,
    if (notes != null) 'notes': notes,
  };
}

class _PromotionExecutionApi {
  _PromotionExecutionApi({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: dotenv.get('API_BASE_URL'),
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 30),
              validateStatus: (status) => status != null,
              headers: {
                'Accept': 'application/json',
                'Authorization': 'Bearer ${dotenv.maybeGet('API_TOKEN') ?? ''}',
              },
            ),
          );

  static const String _promotionsPath = '/api/promotions';

  final Dio _dio;

  Future<_Paged<Promotion>> listPromotions({
    required int page,
    required int perPage,
  }) async {
    final response = await _dio.get<Object?>(
      _promotionsPath,
      queryParameters: {'page': page, 'per_page': perPage},
    );
    _ensureSuccess(response);
    final rows = _extractRows(response.data);
    return _Paged(
      rows.map(Promotion.fromJson).toList(),
      _parseMeta(response.data),
    );
  }

  Future<_PromotionDetail> getPromotion(int id) async {
    final response = await _dio.get<Object?>('$_promotionsPath/$id');
    _ensureSuccess(response);
    return _parseDetail(response.data);
  }

  Future<_PromotionDetail> execute(_ExecutionRequest request) async {
    final response = await _dio.post<Object?>(
      _promotionsPath,
      data: request.toJson(),
    );
    _ensureSuccess(response);
    return _parseDetail(response.data);
  }

  Future<_PromotionDetail> undo(int id) async {
    final response = await _dio.post<Object?>('$_promotionsPath/$id/undo');
    _ensureSuccess(response);
    return _parseDetail(response.data);
  }

  Future<List<AcademicYear>> fetchAcademicYears() =>
      _fetchAll('/api/academic-years', AcademicYear.fromJson);

  Future<List<Section>> fetchSections() =>
      _fetchAll('/api/sections', Section.fromJson);

  Future<List<T>> _fetchAll<T>(
    String path,
    T Function(Map<String, dynamic> json) parse,
  ) async {
    final all = <T>[];
    var page = 1;
    while (page <= 50) {
      final response = await _dio.get<Object?>(
        path,
        queryParameters: {'page': page, 'per_page': 100},
      );
      _ensureSuccess(response);
      all.addAll(_extractRows(response.data).map(parse));
      final meta = _parseMeta(response.data);
      if (meta == null || page >= meta.lastPage) break;
      page++;
    }
    return all;
  }

  _PromotionDetail _parseDetail(Object? body) {
    final data = body is Map ? body['data'] : null;
    if (data is! Map) {
      throw const FormatException('Respons promosi harus berisi object data.');
    }
    final json = Map<String, dynamic>.from(data);
    final rawItems = json['items'];
    final items = <PromotionItem>[];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is! Map) {
          throw const FormatException(
            'Setiap item promosi harus berupa object JSON.',
          );
        }
        items.add(PromotionItem.fromJson(Map<String, dynamic>.from(item)));
      }
    }
    return _PromotionDetail(Promotion.fromJson(json), items);
  }

  List<Map<String, dynamic>> _extractRows(Object? body) {
    Object? data = body is Map ? body['data'] : body;
    if (data is Map && data['data'] is List) data = data['data'];
    if (data is! List) {
      throw const FormatException('Respons daftar harus berupa array JSON.');
    }
    return data.map((item) {
      if (item is! Map) {
        throw const FormatException('Setiap item daftar harus berupa object.');
      }
      return Map<String, dynamic>.from(item);
    }).toList();
  }

  _PageMeta? _parseMeta(Object? body) {
    if (body is! Map) return null;
    Object? meta = body['meta'];
    if (meta is! Map && body['data'] is Map) meta = body['data'];
    if (meta is! Map) return null;
    final lastPage = _asInt(meta['last_page']);
    if (lastPage == null) return null;
    return _PageMeta(
      currentPage: _asInt(meta['current_page']) ?? 1,
      lastPage: lastPage,
      perPage: _asInt(meta['per_page']) ?? 0,
      total: _asInt(meta['total']) ?? 0,
    );
  }

  int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  void _ensureSuccess(Response<Object?> response) {
    final status = response.statusCode;
    if (status != null && status >= 200 && status < 300) return;

    final body = response.data;
    var message = body is Map && body['message'] is String
        ? body['message'] as String
        : 'Permintaan gagal (HTTP ${status ?? 'unknown'}).';

    final details = <String>[];
    if (body is Map && body['errors'] is Map) {
      for (final value in (body['errors'] as Map).values) {
        if (value is List) {
          details.addAll(value.whereType<String>());
        } else if (value is String) {
          details.add(value);
        }
      }
    }

    if (status == 401) {
      message =
          'Sesi tidak valid atau token API belum diatur. Silakan masuk '
          'kembali.';
    } else if (status == 403) {
      message =
          'Akun ini tidak memiliki izin untuk proses ini (hanya admin dan '
          'kepala sekolah).';
    } else if (status == 404) {
      message = 'Data promosi tidak ditemukan.';
    }

    throw _PromotionApiException(
      details.isEmpty ? message : details.join('\n'),
      statusCode: status,
    );
  }
}
// END TASK task-11-promotion-execution
