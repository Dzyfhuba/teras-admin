import 'package:material_ui/material_ui.dart';
import 'package:teras_admin/features/school_bells/data/models/school_bell.dart';

const schoolBellDays = <String, String>{
  'senin': 'Senin',
  'selasa': 'Selasa',
  'rabu': 'Rabu',
  'kamis': 'Kamis',
  'jumat': 'Jumat',
  'sabtu': 'Sabtu',
};

const _schoolBellScheduleTypes = <String, String>{
  'masuk': 'Masuk',
  'istirahat': 'Istirahat',
  'pulang': 'Pulang',
};

class SchoolBellEditorResult {
  const SchoolBellEditorResult.save(this.input) : delete = false;
  const SchoolBellEditorResult.delete() : input = null, delete = true;

  final SchoolBellInput? input;
  final bool delete;
}

class SchoolBellEditorDialog extends StatefulWidget {
  const SchoolBellEditorDialog({
    required this.isException,
    this.bell,
    this.initialDate,
    super.key,
  });

  final SchoolBell? bell;
  final DateTime? initialDate;
  final bool isException;

  @override
  State<SchoolBellEditorDialog> createState() => _SchoolBellEditorDialogState();
}

class _SchoolBellEditorDialogState extends State<SchoolBellEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.bell?.name);
  late final _durationController = TextEditingController(
    text: (widget.bell?.durationSeconds ?? 0).toString(),
  );
  late String _scheduleType = widget.bell?.scheduleType ?? 'masuk';
  late String _day =
      widget.bell?.day ?? _dayFor(widget.initialDate ?? DateTime.now());
  late TimeOfDay _time = _parseTime(widget.bell?.time);
  late DateTime _exceptionDate =
      widget.bell?.exceptionDate ?? widget.initialDate ?? DateTime.now();
  late bool _isActive = widget.bell?.isActive ?? true;
  late bool _isException = widget.isException;

  @override
  void dispose() {
    _nameController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.bell == null ? 'Tambah jadwal bel' : 'Edit jadwal bel';
    if (MediaQuery.sizeOf(context).width <= 600) {
      return Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(
            title: Text(title),
            leading: IconButton(
              tooltip: 'Tutup',
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _buildFormFields(),
            ),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  if (widget.bell != null)
                    IconButton(
                      tooltip: 'Hapus jadwal',
                      onPressed: _delete,
                      icon: const Icon(Icons.delete_outline),
                    ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: _save, child: const Text('Simpan')),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(child: _buildFormFields()),
      ),
      actions: [
        if (widget.bell != null)
          TextButton.icon(
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Hapus'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _save, child: const Text('Simpan')),
      ],
    );
  }

  Widget _buildFormFields() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Nama jadwal'),
            validator: _required,
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Pola jadwal',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: false, label: Text('Berulang')),
              ButtonSegment(value: true, label: Text('Tanggal khusus')),
            ],
            selected: {_isException},
            onSelectionChanged: (selection) =>
                setState(() => _isException = selection.first),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              _isException
                  ? 'Jadwal hanya berlaku pada satu tanggal.'
                  : 'Jadwal berulang setiap minggu pada hari yang dipilih.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 8),
          if (_isException)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tanggal'),
              subtitle: Text(_formatDate(_exceptionDate)),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: _selectDate,
            )
          else
            DropdownButtonFormField<String>(
              initialValue: _day,
              decoration: const InputDecoration(labelText: 'Hari'),
              items: schoolBellDays.entries
                  .map(
                    (entry) => DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _day = value);
              },
            ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Waktu'),
            subtitle: Text(_formatTime(_time)),
            trailing: const Icon(Icons.schedule_outlined),
            onTap: _selectTime,
          ),
          TextFormField(
            controller: _durationController,
            decoration: const InputDecoration(
              labelText: 'Durasi (detik)',
              helperText: '0 sampai 3600 detik',
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              final duration = int.tryParse(value ?? '');
              if (duration == null) {
                return 'Masukkan durasi dalam angka.';
              }
              if (duration < 0) {
                return 'Durasi tidak boleh negatif.';
              }
              if (duration > 3600) {
                return 'Durasi maksimal 3600 detik.';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _scheduleType,
            decoration: const InputDecoration(labelText: 'Jenis jadwal'),
            items: _schoolBellScheduleTypes.entries
                .map(
                  (entry) => DropdownMenuItem(
                    value: entry.key,
                    child: Text(entry.value),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _scheduleType = value);
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Jadwal aktif'),
            value: _isActive,
            onChanged: (value) => setState(() => _isActive = value),
          ),
        ],
      ),
    );
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Wajib diisi.' : null;

  void _delete() {
    Navigator.pop(context, const SchoolBellEditorResult.delete());
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final date = _isException ? _dateOnly(_exceptionDate) : null;
    final day = _isException ? null : _day;
    Navigator.pop(
      context,
      SchoolBellEditorResult.save(
        SchoolBellInput(
          name: _nameController.text.trim(),
          day: day,
          time: _formatTime(_time),
          durationSeconds: int.parse(_durationController.text),
          scheduleType: _scheduleType,
          exceptionDate: date,
          isActive: _isActive,
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _exceptionDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) setState(() => _exceptionDate = date);
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(context: context, initialTime: _time);
    if (time != null) setState(() => _time = time);
  }
}

String _dayFor(DateTime date) {
  final weekdayIndex = date.weekday - 1;
  return schoolBellDays.keys.elementAt(weekdayIndex == 6 ? 0 : weekdayIndex);
}

TimeOfDay _parseTime(String? time) {
  if (time == null) return TimeOfDay.now();
  final parts = time.split(':');
  if (parts.length < 2) return TimeOfDay.now();
  return TimeOfDay(
    hour: int.tryParse(parts[0]) ?? 0,
    minute: int.tryParse(parts[1]) ?? 0,
  );
}

String _formatTime(TimeOfDay time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';

String _formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/${date.year}';

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
