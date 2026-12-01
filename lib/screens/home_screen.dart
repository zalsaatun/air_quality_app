import 'package:flutter/material.dart';
import 'package:air_quality_app/services/aqi_service.dart';
import 'package:air_quality_app/models/aqi_data.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AqiService _aqiService = AqiService();

  late Future<AqiData> _aqiFuture;

  @override
  void initState() {
    super.initState();
    _aqiFuture = _aqiService.fetchAqi('makassar');
  }

  void refreshData() {
    setState(() {
      _aqiFuture = _aqiService.fetchAqi('makassar');
    });
  }

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF244C3A);
    const sageGreen = Color(0xFF8FAF91);
    const background = Color(0xFFF4F7F1);

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: FutureBuilder<AqiData>(
          future: _aqiFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: darkGreen,
                ),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.cloud_off_rounded,
                        size: 55,
                        color: sageGreen,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Gagal mengambil data',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: darkGreen,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: refreshData,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (!snapshot.hasData) {
              return const Center(
                child: Text('Data tidak ditemukan'),
              );
            }

            final data = snapshot.data!;

            return RefreshIndicator(
              color: darkGreen,
              onRefresh: () async {
                refreshData();
              },
              child: ListView(
                padding: const EdgeInsets.all(22),
                children: [
                  // HEADER
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Breathe Better',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: darkGreen,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Pantau kualitas udara di sekitarmu',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.eco_rounded,
                          color: sageGreen,
                          size: 28,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // LOCATION
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: sageGreen,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          data.cityName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: darkGreen,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: refreshData,
                        icon: const Icon(
                          Icons.refresh_rounded,
                          color: darkGreen,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // AQI CARD
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: darkGreen,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Air Quality Index',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              data.aqi?.toString() ?? '--',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 58,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                data.category,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          data.aqi == null
                              ? 'Nilai AQI belum tersedia dari stasiun ini.'
                              : 'Pantau kondisi udara sebelum beraktivitas.',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // AIR INFORMATION
                  const Text(
                    'Informasi Kualitas Udara',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoCard(
                          icon: Icons.air_rounded,
                          title: 'Polutan Dominan',
                          value: data.dominantPollutant.toUpperCase(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildInfoCard(
                          icon: Icons.thermostat_rounded,
                          title: 'Suhu',
                          value: data.temperature == null
                              ? '--'
                              : '${data.temperature!.toStringAsFixed(1)} °C',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  _buildInfoCard(
                    icon: Icons.water_drop_rounded,
                    title: 'Kelembapan',
                    value: data.humidity == null
                        ? '--'
                        : '${data.humidity!.toStringAsFixed(0)}%',
                  ),

                  const SizedBox(height: 28),

                  // UPDATE TIME
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          color: sageGreen,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Waktu pengukuran',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: darkGreen,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                data.time,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Center(
                    child: Text(
                      'Breathe Better, Live Better 🌿',
                      style: TextStyle(
                        color: sageGreen,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: const Color(0xFF8FAF91),
            size: 26,
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF244C3A),
            ),
          ),
        ],
      ),
    );
  }
}