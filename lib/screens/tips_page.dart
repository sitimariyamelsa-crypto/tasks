import 'package:flutter/material.dart';

class TipsPage extends StatelessWidget {
  const TipsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Data Tips Belajar
    final List<Map<String, String>> tips = [
      {
        'title': 'Teknik Pomodoro',
        'desc': 'Fokus belajar 25 menit, lalu istirahat 5 menit agar otak tetap segar.',
        'icon': '⏳'
      },
      {
        'title': 'Metode Feynman',
        'desc': 'Pahami materi sulit dengan cara mencoba mengajarkannya kembali ke orang lain.',
        'icon': '🎓'
      },
      {
        'title': 'Active Recall',
        'desc': 'Uji ingatanmu secara aktif dengan menutup buku, jangan hanya membaca ulang.',
        'icon': '🧠'
      },
      {
        'title': 'Spaced Repetition',
        'desc': 'Ulangi materi secara berkala (hari ini, lusa, seminggu lagi) agar tidak cepat lupa.',
        'icon': '🔁'
      },
      {
        'title': 'Learning by Doing',
        'desc': 'Teori saja tidak cukup, segera praktikkan materi ke dalam bentuk kode atau latihan.',
        'icon': '💻'
      },
      {
        'title': 'Jaga Konsistensi',
        'desc': 'Lebih baik belajar 30 menit setiap hari daripada 5 jam sekaligus tapi jarang.',
        'icon': '🌟'
      },
    ];

    // MENGGUNAKAN CONTAINER GRADIENT (TANPA SCAFFOLD)
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 20),
          const Text(
            '6 Strategi Belajar Efektif',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.indigo,
            ),
          ),
          const SizedBox(height: 15),
          
          // Grid Tips Belajar
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, 
                childAspectRatio: 0.8,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
              ),
              itemCount: tips.length,
              itemBuilder: (context, index) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.indigo.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tips[index]['icon']!,
                        style: const TextStyle(fontSize: 30),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        tips[index]['title']!,
                        style: const TextStyle(
                          color: Colors.indigo,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const Divider(color: Colors.indigoAccent, thickness: 1),
                      Expanded(
                        child: Text(
                          tips[index]['desc']!,
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 12,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}