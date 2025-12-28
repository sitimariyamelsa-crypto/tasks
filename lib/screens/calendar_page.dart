import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../database/db_helper.dart';
// Jika fungsi _confirmDelete masih ada dan menggunakan notifikasi, jangan hapus import ini

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  CalendarPageState createState() => CalendarPageState(); // Hapus '_'
}

// Hapus '_' agar menjadi Public
class CalendarPageState extends State<CalendarPage> { 
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  List<Map<String, dynamic>> _tasks = [];
  Set<String> _taskDates = {}; // Peringatan 'unused field' akan hilang jika digunakan di build

  @override
  void initState() {
    super.initState();
    loadTasks(); // Panggil fungsi tanpa '_'
    loadTaskDates(); 
  }

  // Fungsi dibuat Public agar bisa dipanggil via GlobalKey di main.dart
  Future<void> loadTaskDates() async {
    final dates = await DBHelper.getAllTaskDates();
    setState(() => _taskDates = dates.toSet());
  }

  Future<void> loadTasks() async {
    final date = _selectedDay.toIso8601String().split('T')[0];
    final data = await DBHelper.getTasksByDate(date);
    setState(() => _tasks = data);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TableCalendar(
          focusedDay: _focusedDay,
          firstDay: DateTime.utc(2020),
          lastDay: DateTime.utc(2030),
          selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
          onDaySelected: (selected, focused) {
            setState(() {
              _selectedDay = selected;
              _focusedDay = focused;
            });
            loadTasks();
          },
          calendarBuilders: CalendarBuilders(
            markerBuilder: (context, day, _) {
              // Gunakan _taskDates di sini agar peringatan 'unused_field' hilang
              final key = day.toIso8601String().split('T')[0];
              if (_taskDates.contains(key)) {
                return Positioned(
                  bottom: 6,
                  child: Container(
                    width: 6, height: 6,
                    decoration: const BoxDecoration(color: Colors.indigo, shape: BoxShape.circle),
                  ),
                );
              }
              return null;
            },
          ),
          headerStyle: const HeaderStyle(titleCentered: true, formatButtonVisible: false),
        ),
        Expanded(
          child: _tasks.isEmpty
              ? const Center(child: Text('Tidak ada tugas'))
              : ListView.builder(
                  itemCount: _tasks.length,
                  itemBuilder: (_, i) {
                    final task = _tasks[i];
                    return Card(
                       margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                       child: ListTile(title: Text(task['title'])),
                    );
                  },
                ),
        ),
      ],
    );
  }
}