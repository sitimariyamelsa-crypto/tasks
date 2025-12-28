import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import '../services/notification_service.dart';

class AddTaskPage extends StatefulWidget {
  final DateTime selectedDate;
  final Map<String, dynamic>? task;

  const AddTaskPage({super.key, required this.selectedDate, this.task});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  late DateTime _date;
  late TimeOfDay _time;

  bool get isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();

    if (isEdit) {
      _titleController.text = widget.task!['title'] ?? '';
      _descController.text = widget.task!['description'] ?? '';
      _date = DateTime.parse(widget.task!['date']);
      
      final timeStr = widget.task!['time'];
      try {
        if (timeStr.contains(RegExp(r'[a-zA-Z]'))) {
          final cleanStr = timeStr.replaceAll(RegExp(r'[\u202F\u00A0]'), ' ');
          final dt = DateFormat('h:mm a').parse(cleanStr);
          _time = TimeOfDay.fromDateTime(dt);
        } else {
          final t = timeStr.split(':');
          _time = TimeOfDay(hour: int.parse(t[0]), minute: int.parse(t[1]));
        }
      } catch (e) {
        _time = TimeOfDay.now();
      }
    } else {
      _date = widget.selectedDate;
      _time = TimeOfDay.now();
    }
  }

  @override
  void dispose() {
    // Membersihkan controller untuk mencegah kebocoran memori
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final titleText = _titleController.text.trim();
    if (titleText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul tidak boleh kosong!')),
      );
      return;
    }

    final taskDateTime = DateTime(
      _date.year, _date.month, _date.day,
      _time.hour, _time.minute,
    );

    final data = {
      'title': titleText,
      'description': _descController.text.trim(),
      'date': DateFormat('yyyy-MM-dd').format(_date),
      'time': '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}',
    };

    int id;
    if (isEdit) {
      id = widget.task!['id'];
      await DBHelper.updateTask(id, data);
    } else {
      id = await DBHelper.insertTask(data);
    }

    await NotificationService.scheduleTaskNotification(
      id: id,
      title: titleText,
      body: _descController.text.isEmpty
          ? 'Ada tugas yang harus kamu kerjakan'
          : _descController.text,
      scheduledDate: taskDateTime,
    );

    // Menangani 'use_build_context_synchronously' agar tidak error saat navigasi
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Tugas' : 'Tambah Tugas'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView( // Agar tidak error saat keyboard muncul
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Judul Tugas',
                prefixIcon: const Icon(Icons.title, color: Colors.indigo),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Deskripsi',
                prefixIcon: const Icon(Icons.description, color: Colors.indigo),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 25),
            
            // Picker Tanggal
            _buildPickerTile(
              label: 'Tanggal',
              value: DateFormat('dd MMMM yyyy').format(_date),
              icon: Icons.calendar_today,
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );
                if (d != null) setState(() => _date = d);
              },
            ),
            const SizedBox(height: 15),

            // Picker Jam
            _buildPickerTile(
              label: 'Waktu',
              value: _time.format(context),
              icon: Icons.access_time,
              onTap: () async {
                final t = await showTimePicker(
                  context: context,
                  initialTime: _time,
                );
                if (t != null) setState(() => _time = t);
              },
            ),
            
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  isEdit ? 'UPDATE TUGAS' : 'SIMPAN TUGAS',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget helper untuk merapikan tampilan picker
  Widget _buildPickerTile({
    required String label, 
    required String value, 
    required IconData icon, 
    required VoidCallback onTap
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.indigo),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              ],
            ),
            const Spacer(),
            const Icon(Icons.arrow_drop_down, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}