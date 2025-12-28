import 'package:flutter/material.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Data dummy untuk grafik (Hari, Persentase tinggi 0.0 - 1.0)
    final List<Map<String, dynamic>> weeklyData = [
      {'day': 'Sun', 'value': 0.4},
      {'day': 'Mon', 'value': 0.6},
      {'day': 'Tue', 'value': 0.8}, // Paling tinggi sesuai gambar
      {'day': 'Wed', 'value': 0.3},
      {'day': 'Thu', 'value': 0.7},
      {'day': 'Fri', 'value': 0.3},
      {'day': 'Sat', 'value': 0.5},
    ];

    return Scaffold(
      extendBodyBehindAppBar: true, // Agar background menyatu ke atas
      appBar: AppBar(
        title: const Text('Statistik', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)], // Nuansa biru muda
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 100, 20, 20),
          child: Column(
            children: [
              // Search Bar Dummy (Sesuai desain)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.blueAccent),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: const TextField(
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    border: InputBorder.none,
                    icon: Icon(Icons.search, color: Colors.blue),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Card Total Belajar
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.blue.withOpacity(0.3)),
                ),
                child: Column(
                  children: const [
                    Text(
                      'Total Belajar Minggu ini',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.indigo,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '4 jam 20 menit',
                      style: TextStyle(
                        fontSize: 24,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Chart Area
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Progres Mingguan',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Grafik Batang Manual
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: weeklyData.map((data) {
                            return _buildBar(data['day'], data['value']);
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBar(String day, double percent) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Batang biru
        LayoutBuilder(
          builder: (ctx, constraints) {
            // Tinggi fix 200 sebagai referensi max height
            return Container(
              width: 12,
              height: 150 * percent, // Tinggi dinamis
              decoration: BoxDecoration(
                color: const Color(0xFF4285F4), // Warna biru Google/Studia
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }
        ),
        const SizedBox(height: 8),
        // Label Hari
        Text(
          day,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}