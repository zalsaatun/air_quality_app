import 'dart:convert';
import 'dart:async';

import 'package:http/http.dart' as http;

import '../models/aqi_data.dart';

class AqiService {
  static const String _token = 'e927e1d5dcc1c841719904dba8fbb41d89a7fb99';

  Future<AqiData> fetchAqi(String city) async {
    // Station ID untuk Makassar
    const stationId = 'A416851';

    final url = Uri.parse(
      'https://api.waqi.info/feed/$stationId/?token=$_token',
    );

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw Exception('Server bermasalah: ${response.statusCode}');
      }

      // Tambahkan print di sini
      print('DATA AQI DARI API: ${response.body}');

      final json = jsonDecode(response.body);

      if (json['status'] != 'ok') {
        throw Exception('API Error: ${json['data']}');
      }
      print('DATA AQI DARI API: ${response.body}');

      return AqiData.fromJson(json);
    } on TimeoutException {
      throw Exception('Koneksi terlalu lama, coba lagi');
    } on http.ClientException {
      throw Exception('Tidak ada koneksi internet');
    }
  }
}
