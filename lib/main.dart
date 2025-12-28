import 'package:flutter/material.dart';
// Gunakan format package: agar import terdeteksi dengan benar
import 'package:tasks/screens/calendar_page.dart';
import 'package:tasks/screens/pomodoro_page.dart';
import 'package:tasks/screens/statistics_page.dart';
import 'package:tasks/screens/tips_page.dart';
import 'package:tasks/screens/add_task_page.dart';
import 'package:tasks/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init(); 
  runApp(const TasksApp());
}

class TasksApp extends StatelessWidget {
  const TasksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  // Sekarang CalendarPageState sudah Public, jadi tidak akan error lagi
  final GlobalKey<CalendarPageState> _calendarKey = GlobalKey<CalendarPageState>();

  final List<String> _titles = ['Kalender Tugas', 'Pomodoro Timer', 'Statistik', 'Tips'];

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [
      CalendarPage(key: _calendarKey), 
      const PomodoroPage(),
      const StatisticsPage(),
      const TipsPage(),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(_titles[_selectedIndex])),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.indigo),
              child: Text('Studia Menu', style: TextStyle(color: Colors.white, fontSize: 20)),
            ),
            _buildDrawerItem(0, Icons.calendar_today, 'Kalender'),
            _buildDrawerItem(1, Icons.hourglass_bottom, 'Pomodoro'),
            _buildDrawerItem(2, Icons.bar_chart, 'Statistik'),
            _buildDrawerItem(3, Icons.lightbulb_outline, 'Tips'),
          ],
        ),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AddTaskPage(selectedDate: DateTime.now())),
                );
                // Memanggil fungsi refresh di CalendarPage lewat GlobalKey
                if (result == true) {
                  _calendarKey.currentState?.loadTasks();
                  _calendarKey.currentState?.loadTaskDates();
                }
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildDrawerItem(int index, IconData icon, String title) {
    return ListTile(
      leading: Icon(icon, color: _selectedIndex == index ? Colors.indigo : null),
      title: Text(title),
      onTap: () {
        setState(() => _selectedIndex = index);
        Navigator.pop(context);
      },
    );
  }
}