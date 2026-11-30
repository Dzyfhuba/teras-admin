import 'package:material_ui/material_ui.dart';
import 'package:teras_admin/features/school_bells/data/models/school_bell.dart';

const schoolBellDays = <String, String>{
  'senin': 'Senin',
  'selasa': 'Selasa',
  'rabu': 'Rabu',
  'kamis': 'Kamis',
  'jumat': 'Jumat',
  'sabtu': 'Sabtu',
  'minggu': 'Minggu',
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
  late final _typeController = TextEditingController(
    text: widget.bell?.scheduleType ?? 'masuk',
  );
  late String _day =
      widget.bell?.day ?? _dayFor(widget.initialDate ?? DateTime.now());
  late TimeOfDay _time = _parseTime(widget.bell?.time);
  late DateTime _exceptionDate =
      widget.bell?.exceptionDate ?? widget.initialDate ?? DateTime.now();
  late bool _isActive = widget.bell?.isActive ?? true;

  @override
  void dispose() {
    _nameController.dispose();
    _durationController.dispose();
    _typeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.bell == null ? 'Tambah jadwal bel' : 'Edit jadwal bel',
      ),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Nama jadwal'),
                  validator: _required,
                ),
                const SizedBox(height: 12),
                if (widget.isException)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Tanggal pengecualian'),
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
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || int.tryParse(value) == null) {
                      return 'Masukkan durasi dalam angka.';
                    }
                    if (int.parse(value) < 0) {
                      return 'Durasi tidak boleh negatif.';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _typeController,
                  decoration: const InputDecoration(
                    labelText: 'Jenis jadwal',
                    hintText: 'mis. masuk, istirahat, pulang',
                  ),
                  validator: _required,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Jadwal aktif'),
                  value: _isActive,
                  onChanged: (value) => setState(() => _isActive = value),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        if (widget.bell != null)
          TextButton.icon(
            onPressed: () =>
                Navigator.pop(context, const SchoolBellEditorResult.delete()),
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

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Wajib diisi.' : null;

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final date = widget.isException ? _dateOnly(_exceptionDate) : null;
    final day = widget.isException ? _dayFor(_exceptionDate) : _day;
    Navigator.pop(
      context,
      SchoolBellEditorResult.save(
        SchoolBellInput(
          name: _nameController.text.trim(),
          day: day,
          time: _formatTime(_time),
          durationSeconds: int.parse(_durationController.text),
          scheduleType: _typeController.text.trim(),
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

String _dayFor(DateTime date) =>
    schoolBellDays.keys.elementAt(date.weekday - 1);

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
