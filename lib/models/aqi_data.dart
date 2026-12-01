class AqiData {
  final int aqi;
  final String cityName;
  final String dominantPollutant;
  final double? temperature;
  final double? humidity;
  final String time;

  AqiData({
    required this.aqi,
    required this.cityName,
    required this.dominantPollutant,
    required this.temperature,
    required this.humidity,
    required this.time,
  });

  factory AqiData.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final iaqi = data['iaqi'] ?? {};

    return AqiData(
      aqi: int.tryParse(data['aqi'].toString()) ?? 0,
      cityName: data['city']['name'] ?? 'Tidak diketahui',
      dominantPollutant: data['dominentpol'] ?? '-',
      temperature: (iaqi['t']?['v'] as num?)?.toDouble(),
      humidity: (iaqi['h']?['v'] as num?)?.toDouble(),
      time: data['time']?['s'] ?? '-',
    );
  }

  /// Kategori kualitas udara berdasarkan nilai AQI
  String get category {
    if (aqi <= 50) return 'Baik';
    if (aqi <= 100) return 'Sedang';
    if (aqi <= 150) return 'Tidak sehat bagi kelompok sensitif';
    if (aqi <= 200) return 'Tidak sehat';
    if (aqi <= 300) return 'Sangat tidak sehat';
    return 'Berbahaya';
  }
}
