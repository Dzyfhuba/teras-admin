import 'dart:math';

import 'package:calendar_view/calendar_view.dart';
// calendar_view uses Flutter Material widgets, separate from material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as flutter_material;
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
  static const _weekdayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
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

  late final SchoolBellRepository _repository = widget.repository ?? SchoolBellRepository();
  late final EventController<Object?> _controller = EventController<Object?>(eventFilter: _filterEvents);

  _BellTab _selectedTab = _BellTab.daily;
  _CalendarMode _calendarMode = _CalendarMode.month;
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
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Bel Sekolah', style: Theme.of(context).textTheme.headlineMedium)),
              FilledButton.icon(
                onPressed: _isSaving ? null : () => _editBell(),
                icon: const Icon(Icons.add),
                label: const Text('Tambah jadwal'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SegmentedButton<_BellTab>(
                segments: const [
                  ButtonSegment(value: _BellTab.daily, label: Text('Jadwal Harian')),
                  ButtonSegment(value: _BellTab.exceptions, label: Text('Jadwal Pengecualian')),
                  ButtonSegment(value: _BellTab.all, label: Text('Semua Jadwal')),
                ],
                selected: {_selectedTab},
                onSelectionChanged: (selection) {
                  final selectedTab = selection.first;
                  if (selectedTab == _selectedTab) return;
                  setState(() => _selectedTab = selectedTab);
                  _loadBells();
                },
              ),
              SegmentedButton<_CalendarMode>(
                segments: const [
                  ButtonSegment(value: _CalendarMode.month, icon: Icon(Icons.calendar_month), label: Text('Bulan')),
                  ButtonSegment(value: _CalendarMode.week, icon: Icon(Icons.view_week_outlined), label: Text('Minggu')),
                  ButtonSegment(value: _CalendarMode.day, icon: Icon(Icons.view_day_outlined), label: Text('Hari')),
                ],
                selected: {_calendarMode},
                onSelectionChanged: (selection) => setState(() => _calendarMode = selection.first),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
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
              child: flutter_material.Material(color: Theme.of(context).colorScheme.surface, child: _buildCalendar()),
            ),
          if (_isSaving) const LinearProgressIndicator(),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    switch (_calendarMode) {
      case _CalendarMode.month:
        return MonthView<Object?>(
          key: const ValueKey(_CalendarMode.month),
          controller: _controller,
          monthViewStyle: const MonthViewStyle(cellAspectRatio: 2),
          monthViewBuilders: MonthViewBuilders<Object?>(
            headerStringBuilder: (date, {secondaryDate}) => '${_monthNames[date.month - 1]} ${date.year}',
            weekDayStringBuilder: (day) => _weekdayNames[day],
            onEventTap: (event, _) {
              final bell = event.event;
              if (bell is SchoolBell) _editBell(bell: bell);
            },
          ),
        );
      case _CalendarMode.week:
        return WeekView<Object?>(
          key: const ValueKey(_CalendarMode.week),
          controller: _controller,
          weekDayStringBuilder: (day) => _weekdayNames[day],
          headerStringBuilder: (date, {secondaryDate}) => '${_monthNames[date.month - 1]} ${date.year}',
          onEventTap: (events, _) => _selectBell(events),
        );
      case _CalendarMode.day:
        return DayView<Object?>(
          key: const ValueKey(_CalendarMode.day),
          controller: _controller,
          dateStringBuilder: (date, {secondaryDate}) => '${date.day} ${_monthNames[date.month - 1]} ${date.year}',
          eventTileBuilder: (context, event, boundary, startDuration, endDuration) {
            final bell = event.first.event;
            debugPrint('Building event tile for bell: ${bell is SchoolBell ? bell.name : 'Unknown'}'); // Debugging line
            if (bell is! SchoolBell) return const SizedBox.shrink();
            return Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: _eventColor(bell), borderRadius: BorderRadius.circular(4)),
              child: Text('${bell.time}  ${bell.name}', style: const TextStyle(color: Colors.white)),
            );
          },
          onEventTap: (events, _) => _selectBell(events),
        );
    }
  }

  List<CalendarEventData<Object?>> _filterEvents(DateTime date, List<CalendarEventData<Object?>> events) {
    final matching = <CalendarEventData<Object?>>[];
    for (final event in events) {
      final bell = event.event;
      if (bell is! SchoolBell) continue;

      final isException = bell.exceptionDate != null;
      if (_selectedTab == _BellTab.daily && isException) continue;
      if (_selectedTab == _BellTab.exceptions && !isException) continue;

      if (bell.exceptionDate case final exceptionDate?) {
        if (!_sameDate(exceptionDate, date)) continue;
      } else if (_weekdayById[bell.day?.toLowerCase()] != date.weekday) {
        continue;
      }

      final time = bell.time.split(':');
      final hour = int.parse(time[0]);
      final minute = int.parse(time[1]);
      final start = DateTime(date.year, date.month, date.day, hour, minute);
      final duration = bell.durationSeconds == 0
          ? const Duration(minutes: 15)
          : Duration(seconds: bell.durationSeconds);
      var end = start.add(duration);
      final lastMinute = DateTime(date.year, date.month, date.day, 23, 59);
      if (end.isAfter(lastMinute)) end = lastMinute;

      matching.add(
        CalendarEventData<Object?>(
          title: '${bell.time}  ${bell.name}',
          date: date,
          startTime: start,
          endTime: end,
          color: _eventColor(bell),
          event: bell,
        ),
      );
    }
    matching.sort((a, b) => a.startTime!.compareTo(b.startTime!));
    return matching;
  }

  Future<void> _loadBells() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final bells = await _repository.getAll();
      debugPrint(bells.map((bell) => 'Loaded bell: ${bell.name} at ${bell.time}').join('\n')); // Debugging line
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      _controller
        ..removeAll(_controller.allEvents.toList())
        ..addAll(
          bells
              .map(
                (bell) => CalendarEventData<Object?>(
                  title: bell.name,
                  date: bell.exceptionDate ?? DateTime(2000, 1, 1),
                  event: bell,
                  color: _eventColor(bell),
                ),
              )
              .toList(),
        );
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
    final isException = bell?.exceptionDate != null || (bell == null && _selectedTab == _BellTab.exceptions);
    final result = await showDialog<SchoolBellEditorResult>(
      context: context,
      builder: (context) => SchoolBellEditorDialog(bell: bell, initialDate: initialDate, isException: isException),
    );
    if (result == null || !mounted) return;

    if (result.delete && bell != null) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Hapus jadwal bel?'),
          content: Text('Jadwal "${bell.name}" akan dihapus.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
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
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(result.delete ? 'Jadwal dihapus.' : 'Jadwal disimpan.')));
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan jadwal: $error')));
    }
  }

  bool _sameDate(DateTime first, DateTime second) =>
      first.year == second.year && first.month == second.month && first.day == second.day;

  Future<void> _selectBell(List<CalendarEventData<Object?>> events) async {
    final bells = events.map((event) => event.event).whereType<SchoolBell>().toList();
    if (bells.isEmpty) return;
    if (bells.length == 1) {
      await _editBell(bell: bells.single);
      return;
    }

    final bell = await showDialog<SchoolBell>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Pilih jadwal bel'),
        children: bells
            .map(
              (bell) => SimpleDialogOption(
                onPressed: () => Navigator.pop(context, bell),
                child: Text('${bell.time}  ${bell.name}'),
              ),
            )
            .toList(),
      ),
    );
    if (bell != null && mounted) await _editBell(bell: bell);
  }
}

Color _eventColor(SchoolBell bell) {
  if (!bell.isActive) return Colors.grey;
  switch (bell.scheduleType.toLowerCase()) {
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
