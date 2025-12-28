import 'dart:async';
import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class PomodoroPage extends StatefulWidget {
  const PomodoroPage({super.key});

  @override
  State<PomodoroPage> createState() => _PomodoroPageState();
}

class _PomodoroPageState extends State<PomodoroPage> {
  // Konfigurasi Waktu (dalam detik)
  static const int workTime = 25 * 60; // 25 Menit
  static const int breakTime = 5 * 60; // 5 Menit

  int _secondsRemaining = workTime;
  bool _isWorkSession = true; // True = Fokus, False = Istirahat
  bool _isRunning = false;
  Timer? _timer;

  int get _totalTime => _isWorkSession ? workTime : breakTime;

  @override
  void dispose() {
    _timer?.cancel(); // Pastikan timer mati saat berpindah halaman
    super.dispose();
  }

  void _startTimer() {
    if (_timer != null) _timer!.cancel();
    setState(() => _isRunning = true);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _completeTimer();
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _secondsRemaining = _isWorkSession ? workTime : breakTime;
    });
  }

  void _switchSession() {
    _timer?.cancel();
    setState(() {
      _isWorkSession = !_isWorkSession;
      _secondsRemaining = _isWorkSession ? workTime : breakTime;
      _isRunning = false;
    });
  }

  Future<void> _completeTimer() async {
    _timer?.cancel();
    setState(() => _isRunning = false);

    // Kirim Notifikasi menggunakan fungsi yang sudah kita buat sebelumnya
    await NotificationService.showInstantNotification(
      title: _isWorkSession ? 'Sesi Fokus Selesai! 🎉' : 'Istirahat Selesai! 🚀',
      body: _isWorkSession
          ? 'Kerja bagus! Waktunya istirahat sejenak.'
          : 'Ayo kembali fokus mengerjakan tugasmu.',
    );

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false, // User harus klik tombol
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(_isWorkSession ? 'Sesi Fokus Selesai!' : 'Istirahat Selesai!'),
        content: Text(_isWorkSession
            ? 'Hebat! Kamu sudah fokus selama 25 menit. Ambil napas sejenak.'
            : 'Siap untuk kembali produktif?'),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _switchSession();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
            child: const Text('Lanjut'),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final int min = seconds ~/ 60;
    final int sec = seconds % 60;
    return '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    double progress = _secondsRemaining / _totalTime;

    // MENGGUNAKAN CENTER/COLUMN (TANPA SCAFFOLD)
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Mode Indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: _isWorkSession ? Colors.indigo.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _isWorkSession ? '🎯 FOKUS KERJA' : '☕ ISTIRAHAT',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _isWorkSession ? Colors.indigo : Colors.green,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 40),

            // Timer Progress
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 280,
                  height: 280,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 12,
                    backgroundColor: Colors.grey.shade200,
                    color: _isWorkSession ? Colors.indigo : Colors.green,
                  ),
                ),
                Column(
                  children: [
                    Text(
                      _formatTime(_secondsRemaining),
                      style: const TextStyle(fontSize: 70, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'menit',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 50),

            // Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Start/Pause Button
                ElevatedButton.icon(
                  onPressed: _isRunning ? _pauseTimer : _startTimer,
                  icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                  label: Text(_isRunning ? 'JEDA' : 'MULAI'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 15),
                    backgroundColor: _isWorkSession ? Colors.indigo : Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                ),
                const SizedBox(width: 20),
                
                // Reset Button
                IconButton.filledTonal(
                  onPressed: _resetTimer,
                  icon: const Icon(Icons.refresh),
                  padding: const EdgeInsets.all(15),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // Switch Mode Button Manual
            TextButton.icon(
              onPressed: _switchSession,
              icon: Icon(_isWorkSession ? Icons.coffee_outlined : Icons.work_outline),
              label: Text(_isWorkSession ? 'Pindah ke Istirahat' : 'Pindah ke Fokus'),
              style: TextButton.styleFrom(foregroundColor: Colors.grey.shade700),
            ),
          ],
        ),
      ),
    );
  }
}