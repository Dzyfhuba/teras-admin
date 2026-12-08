// BEGIN TASK task-13-school-bell
// Prompt: Implement UI jadwal bel di widget ini saja; gunakan model dan openapi.yaml.
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:teras_admin/features/school_bells/data/models/school_bell.dart';
import 'package:teras_admin/features/school_bells/data/repositories/school_bell_repository.dart';
import 'package:teras_admin/features/school_bells/presentation/widgets/school_bell_editor_dialog.dart';

enum _BellTab { daily, exceptions, all }

enum _CalendarMode { month, week, day }

class SchoolBellsPage extends StatefulWidget {
  const SchoolBellsPage({this.repository, super.key});

  final SchoolBellRepository? repository;

  @override
  State<SchoolBellsPage> createState() => _SchoolBellsPageState();
}

class _SchoolBellsPageState extends State<SchoolBellsPage> {
  static const _weekdayById = <String, int>{
    'senin': DateTime.monday,
    'selasa': DateTime.tuesday,
    'rabu': DateTime.wednesday,
    'kamis': DateTime.thursday,
    'jumat': DateTime.friday,
    'sabtu': DateTime.saturday,
    'minggu': DateTime.sunday,
  };
  static const _weekdayNames = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];
  static const _monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  late final SchoolBellRepository _repository =
      widget.repository ?? SchoolBellRepository();
  _BellTab _selectedTab = _BellTab.daily;
  _CalendarMode _calendarMode = _CalendarMode.month;
  DateTime _selectedDate = DateTime.now();
  DateTime? _highlightedDate;
  List<SchoolBell> _bells = [];
  Timer? _highlightBlinkTimer;
  Timer? _highlightEndTimer;
  bool _isHighlightOn = false;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadBells();
  }

  @override
  void dispose() {
    _highlightBlinkTimer?.cancel();
    _highlightEndTimer?.cancel();
    super.dispose();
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
              SizedBox(height: isMobile ? 16 : 20),
              if (isMobile) ...[
                _buildBellTabs(scrollable: true),
                const SizedBox(height: 12),
                _buildMobileDateSelector(),
              ] else
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _buildBellTabs(),
                    SegmentedButton<_CalendarMode>(
                      segments: const [
                        ButtonSegment(
                          value: _CalendarMode.month,
                          icon: Icon(Icons.calendar_month),
                          label: Text('Bulan'),
                        ),
                        ButtonSegment(
                          value: _CalendarMode.week,
                          icon: Icon(Icons.view_week_outlined),
                          label: Text('Minggu'),
                        ),
                        ButtonSegment(
                          value: _CalendarMode.day,
                          icon: Icon(Icons.view_day_outlined),
                          label: Text('Hari'),
                        ),
                      ],
                      selected: {_calendarMode},
                      onSelectionChanged: (selection) =>
                          setState(() => _calendarMode = selection.first),
                    ),
                  ],
                ),
              if (!isMobile) ...[
                const SizedBox(height: 12),
                _buildDesktopDateToolbar(),
              ],
              SizedBox(height: isMobile ? 12 : 16),
              if (_isLoading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, size: 40),
                        const SizedBox(height: 8),
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _loadBells,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: isMobile
                      ? _buildMobileAgenda()
                      : _buildDesktopCalendar(),
                ),
              if (_isSaving) const LinearProgressIndicator(),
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
                'Bel Sekolah',
                style: isMobile
                    ? Theme.of(context).textTheme.headlineSmall
                    : Theme.of(context).textTheme.headlineMedium,
              ),
              if (isMobile) ...[
                const SizedBox(height: 2),
                Text(
                  'Atur jadwal bel dan pengecualian',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        FilledButton.icon(
          onPressed: _isSaving
              ? null
              : () => _editBell(initialDate: _selectedDate),
          icon: const Icon(Icons.add),
          label: Text(isMobile ? 'Tambah' : 'Tambah jadwal'),
        ),
      ],
    );
  }

  Widget _buildBellTabs({bool scrollable = false}) {
    final tabs = SegmentedButton<_BellTab>(
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(value: _BellTab.daily, label: Text('Jadwal Harian')),
        ButtonSegment(value: _BellTab.exceptions, label: Text('Pengecualian')),
        ButtonSegment(value: _BellTab.all, label: Text('Semua')),
      ],
      selected: {_selectedTab},
      onSelectionChanged: (selection) =>
          setState(() => _selectedTab = selection.first),
    );
    if (!scrollable) return tabs;
    return SingleChildScrollView(scrollDirection: Axis.horizontal, child: tabs);
  }

  Widget _buildDesktopDateToolbar() {
    final theme = Theme.of(context);
    return Row(
      children: [
        IconButton(
          tooltip: 'Periode sebelumnya',
          onPressed: () => _movePeriod(-1),
          icon: const Icon(Icons.chevron_left),
        ),
        IconButton(
          tooltip: 'Periode berikutnya',
          onPressed: () => _movePeriod(1),
          icon: const Icon(Icons.chevron_right),
        ),
        OutlinedButton(
          onPressed: () => setState(() => _selectedDate = DateTime.now()),
          child: const Text('Hari ini'),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Text(
            _calendarTitle(),
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(width: 20),
        IconButton(
          tooltip: 'Pilih tanggal',
          onPressed: _pickSelectedDate,
          icon: const Icon(Icons.calendar_month_outlined),
        ),
      ],
    );
  }

  String _calendarTitle() {
    switch (_calendarMode) {
      case _CalendarMode.month:
        return '${_monthNames[_selectedDate.month - 1]} ${_selectedDate.year}';
      case _CalendarMode.week:
        final start = _startOfWeek(_selectedDate);
        final end = start.add(const Duration(days: 6));
        return '${start.day} ${_monthNames[start.month - 1]} - '
            '${end.day} ${_monthNames[end.month - 1]} ${end.year}';
      case _CalendarMode.day:
        return '${_weekdayNames[_selectedDate.weekday - 1]}, '
            '${_selectedDate.day} ${_monthNames[_selectedDate.month - 1]} '
            '${_selectedDate.year}';
    }
  }

  void _movePeriod(int direction) {
    setState(() {
      switch (_calendarMode) {
        case _CalendarMode.month:
          final firstOfMonth = DateTime(
            _selectedDate.year,
            _selectedDate.month + direction,
          );
          final lastDay = DateTime(
            firstOfMonth.year,
            firstOfMonth.month + 1,
            0,
          ).day;
          final day = _selectedDate.day > lastDay ? lastDay : _selectedDate.day;
          _selectedDate = DateTime(firstOfMonth.year, firstOfMonth.month, day);
        case _CalendarMode.week:
          _selectedDate = _selectedDate.add(Duration(days: direction * 7));
        case _CalendarMode.day:
          _selectedDate = _selectedDate.add(Duration(days: direction));
      }
    });
  }

  void _showWeekForDate(DateTime date) {
    _highlightBlinkTimer?.cancel();
    _highlightEndTimer?.cancel();
    final selectedDate = DateTime(date.year, date.month, date.day);
    setState(() {
      _selectedDate = selectedDate;
      _calendarMode = _CalendarMode.week;
      _highlightedDate = selectedDate;
      _isHighlightOn = true;
    });

    _highlightBlinkTimer = Timer.periodic(const Duration(milliseconds: 350), (
      timer,
    ) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _isHighlightOn = !_isHighlightOn);
    });
    _highlightEndTimer = Timer(const Duration(seconds: 5), () {
      _highlightBlinkTimer?.cancel();
      if (!mounted) return;
      setState(() => _isHighlightOn = false);
    });
  }

  Widget _buildMobileDateSelector() {
    final startOfWeek = _startOfWeek(_selectedDate);
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Minggu sebelumnya',
              onPressed: () => _shiftSelectedDate(-7),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    '${_monthNames[_selectedDate.month - 1]} ${_selectedDate.year}',
                    style: theme.textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    '${_weekdayNames[_selectedDate.weekday - 1]}, ${_selectedDate.day} '
                    '${_monthNames[_selectedDate.month - 1]}',
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Hari ini',
              onPressed: () => setState(() => _selectedDate = DateTime.now()),
              icon: const Icon(Icons.today_outlined),
            ),
            IconButton(
              tooltip: 'Pilih tanggal',
              onPressed: _pickSelectedDate,
              icon: const Icon(Icons.calendar_month_outlined),
            ),
            IconButton(
              tooltip: 'Minggu berikutnya',
              onPressed: () => _shiftSelectedDate(7),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(7, (index) {
            final date = startOfWeek.add(Duration(days: index));
            final isSelected = _sameDate(date, _selectedDate);
            return Expanded(
              child: Semantics(
                button: true,
                selected: isSelected,
                label: '${_weekdayNames[index]} ${date.day}',
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => setState(() => _selectedDate = date),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        Text(
                          _weekdayNames[index],
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${date.day}',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: isSelected
                                  ? theme.colorScheme.onPrimary
                                  : theme.colorScheme.onSurface,
                              fontWeight: isSelected ? FontWeight.bold : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildMobileAgenda() {
    final events = _bellsForDate(_selectedDate);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _selectedTab == _BellTab.exceptions
                      ? 'Pengecualian pada tanggal ini'
                      : 'Jadwal pada tanggal ini',
                  style: theme.textTheme.titleSmall,
                ),
              ),
              Text('${events.length} jadwal', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        if (events.isEmpty)
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.event_available_outlined,
                    size: 40,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tidak ada jadwal bel pada tanggal ini.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Ketuk Tambah untuk membuat jadwal.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          )
        else
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 12),
              itemCount: events.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final bell = events[index];
                return Card(
                  clipBehavior: Clip.antiAlias,
                  margin: EdgeInsets.zero,
                  child: InkWell(
                    onTap: () => _editBell(bell: bell),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 4,
                            height: 48,
                            decoration: BoxDecoration(
                              color: _eventColor(bell),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 58,
                            child: Text(
                              bell.time,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  bell.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${bell.scheduleType ?? 'Jadwal'}'
                                  ' · ${_formatDuration(bell.durationSeconds)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Switch(
                            value: bell.isActive,
                            onChanged: _isSaving
                                ? null
                                : (value) => _setBellActive(bell, value),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildDesktopCalendar() {
    switch (_calendarMode) {
      case _CalendarMode.month:
        return _buildDesktopMonth();
      case _CalendarMode.week:
        return _buildDesktopWeek();
      case _CalendarMode.day:
        return _buildDesktopAgenda();
    }
  }

  Widget _buildDesktopMonth() {
    final firstOfMonth = DateTime(_selectedDate.year, _selectedDate.month);
    final dayCount = DateTime(
      _selectedDate.year,
      _selectedDate.month + 1,
      0,
    ).day;
    final start = firstOfMonth.subtract(
      Duration(days: firstOfMonth.weekday - 1),
    );
    final rowCount = ((firstOfMonth.weekday - 1 + dayCount + 6) ~/ 7);
    final theme = Theme.of(context);

    return Column(
      children: [
        Row(
          children: [
            for (final weekday in _weekdayNames)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    weekday,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const Divider(height: 1),
        Expanded(
          child: Column(
            children: List.generate(rowCount, (row) {
              return Expanded(
                child: Row(
                  children: List.generate(7, (column) {
                    final date = start.add(Duration(days: row * 7 + column));
                    return Expanded(
                      child: _buildMonthCell(
                        date,
                        inCurrentMonth: date.month == _selectedDate.month,
                      ),
                    );
                  }),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthCell(DateTime date, {required bool inCurrentMonth}) {
    final theme = Theme.of(context);
    final events = _bellsForDate(date);
    final isSelected = _sameDate(date, _selectedDate);

    return InkWell(
      key: ValueKey('month-day-${date.year}-${date.month}-${date.day}'),
      onTap: () => _showWeekForDate(date),
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            right: BorderSide(color: theme.dividerColor, width: 0.5),
            bottom: BorderSide(color: theme.dividerColor, width: 0.5),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? theme.colorScheme.primary : null,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${date.day}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: isSelected
                        ? theme.colorScheme.onPrimary
                        : inCurrentMonth
                        ? theme.colorScheme.onSurface
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: events.isEmpty
                          ? theme.colorScheme.surfaceContainerHighest
                          : theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '${events.length} jadwal',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: events.isEmpty
                            ? theme.colorScheme.onSurfaceVariant
                            : theme.colorScheme.onPrimaryContainer,
                        fontWeight: events.isEmpty ? null : FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopWeek() {
    final start = _startOfWeek(_selectedDate);
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(7, (index) {
        final date = start.add(Duration(days: index));
        final events = _bellsForDate(date);
        final isSelected = _sameDate(date, _selectedDate);
        final isBlinking =
            _highlightedDate != null && _sameDate(date, _highlightedDate!);
        return Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: isBlinking && _isHighlightOn
                  ? theme.colorScheme.primary.withAlpha(30)
                  : null,
              border: Border(
                right: BorderSide(color: theme.dividerColor, width: 0.5),
              ),
            ),
            child: Column(
              children: [
                InkWell(
                  onTap: () => setState(() {
                    _selectedDate = date;
                    _calendarMode = _CalendarMode.day;
                  }),
                  child: AnimatedContainer(
                    key: ValueKey(
                      'week-day-${date.year}-${date.month}-${date.day}',
                    ),
                    duration: const Duration(milliseconds: 250),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    color: isBlinking
                        ? _isHighlightOn
                              ? theme.colorScheme.primary
                              : theme.colorScheme.primaryContainer
                        : isSelected
                        ? theme.colorScheme.primaryContainer
                        : theme.colorScheme.surfaceContainerHighest,
                    child: Column(
                      children: [
                        Text(
                          _weekdayNames[index],
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: isBlinking && _isHighlightOn
                                ? theme.colorScheme.onPrimary
                                : null,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${date.day}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isBlinking && _isHighlightOn
                                ? theme.colorScheme.onPrimary
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: events.isEmpty
                      ? Center(
                          child: Text(
                            '-',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(8),
                          itemCount: events.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 6),
                          itemBuilder: (context, index) =>
                              _buildWeekEvent(events[index]),
                        ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildWeekEvent(SchoolBell bell) {
    final color = _eventColor(bell);
    return InkWell(
      onTap: () => _editBell(bell: bell),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          border: Border(left: BorderSide(color: color, width: 3)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              bell.time,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: color, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              bell.name,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopAgenda() {
    final events = _bellsForDate(_selectedDate);
    final theme = Theme.of(context);
    if (events.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.event_available_outlined,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              'Tidak ada jadwal bel pada tanggal ini.',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Pilih tanggal lain atau tambahkan jadwal baru.',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 12),
      itemCount: events.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final bell = events[index];
        return Card(
          clipBehavior: Clip.antiAlias,
          margin: EdgeInsets.zero,
          child: Row(
            children: [
              Container(width: 5, height: 72, color: _eventColor(bell)),
              SizedBox(
                width: 120,
                child: Text(
                  bell.time,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => _editBell(bell: bell),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(bell.name, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          '${bell.scheduleType ?? 'Jadwal'}'
                          ' · ${_formatDuration(bell.durationSeconds)}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Switch(
                  value: bell.isActive,
                  onChanged: _isSaving
                      ? null
                      : (value) => _setBellActive(bell, value),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  DateTime _startOfWeek(DateTime date) =>
      DateTime(date.year, date.month, date.day - date.weekday + 1);

  void _shiftSelectedDate(int days) {
    setState(() => _selectedDate = _selectedDate.add(Duration(days: days)));
  }

  Future<void> _pickSelectedDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  String _formatDuration(int seconds) {
    if (seconds == 0) return 'Tanpa durasi';
    if (seconds < 60) return '$seconds detik';
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return remainingSeconds == 0
        ? '$minutes menit'
        : '$minutes mnt $remainingSeconds dtk';
  }

  List<SchoolBell> _bellsForDate(DateTime date) {
    final matching = <SchoolBell>[];
    for (final bell in _bells) {
      if (_selectedTab == _BellTab.daily && bell.isOneOff) continue;
      if (_selectedTab == _BellTab.exceptions && !bell.isOneOff) continue;

      if (bell.isRecurring) {
        if (_weekdayById[bell.day?.toLowerCase()] != date.weekday) continue;
      } else if (bell.isOneOff) {
        if (!_sameDate(bell.exceptionDate!, date)) continue;
      } else {
        continue;
      }

      matching.add(bell);
    }

    matching.sort((first, second) {
      final firstParts = first.time.split(':');
      final secondParts = second.time.split(':');
      final firstMinutes =
          (int.tryParse(firstParts[0]) ?? 0) * 60 +
          (firstParts.length > 1 ? int.tryParse(firstParts[1]) ?? 0 : 0);
      final secondMinutes =
          (int.tryParse(secondParts[0]) ?? 0) * 60 +
          (secondParts.length > 1 ? int.tryParse(secondParts[1]) ?? 0 : 0);
      return firstMinutes.compareTo(secondMinutes);
    });
    return matching;
  }

  Future<void> _loadBells() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final bells = await _repository.getAll();
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _bells = bells;
      });
    } catch (error, stackTrace) {
      if (!mounted) return;

      debugPrint('Gagal memuat jadwal bel: $error');
      debugPrintStack(stackTrace: stackTrace);
      setState(() {
        _isLoading = false;
        _error = 'Gagal memuat jadwal bel: $error';
      });
    }
  }

  Future<void> _editBell({SchoolBell? bell, DateTime? initialDate}) async {
    final isException =
        bell?.isOneOff ?? (bell == null && _selectedTab == _BellTab.exceptions);
    final result = await showDialog<SchoolBellEditorResult>(
      context: context,
      builder: (context) => SchoolBellEditorDialog(
        bell: bell,
        initialDate: initialDate,
        isException: isException,
      ),
    );
    if (result == null || !mounted) return;

    if (result.delete && bell != null) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Hapus jadwal bel?'),
          content: Text('Jadwal "${bell.name}" akan dihapus.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    } else if (result.input == null) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      if (result.delete && bell != null) {
        await _repository.delete(bell.id);
      } else if (bell == null) {
        await _repository.create(result.input!);
      } else {
        await _repository.update(bell.id, result.input!);
      }
      if (!mounted) return;
      setState(() => _isSaving = false);
      await _loadBells();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.delete ? 'Jadwal dihapus.' : 'Jadwal disimpan.',
            ),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menyimpan jadwal: $error')));
    }
  }

  Future<void> _setBellActive(SchoolBell bell, bool isActive) async {
    setState(() => _isSaving = true);
    final updatedBell = bell.copyWith(isActive: isActive);
    try {
      await _repository.update(bell.id, updatedBell.toInput());
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _bells = _bells
            .map((item) => item.id == updatedBell.id ? updatedBell : item)
            .toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isActive ? 'Jadwal bel diaktifkan.' : 'Jadwal bel dinonaktifkan.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah status jadwal bel: $error')),
      );
    }
  }

  bool _sameDate(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}

Color _eventColor(SchoolBell bell) {
  if (!bell.isActive) return Colors.grey;
  switch ((bell.scheduleType ?? '').toLowerCase()) {
    case 'masuk':
      return Colors.indigo;
    case 'istirahat':
      return Colors.orange;
    case 'pulang':
      return Colors.teal;
    default:
      return Colors.blueGrey;
  }
}
// END TASK task-13-school-bell
