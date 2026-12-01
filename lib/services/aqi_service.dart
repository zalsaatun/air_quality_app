import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import '../models/aqi_data.dart';

class AqiService {
  static const String _token = 'e927e1d5dcc1c841719904dba8fbb41d89a7fb99';

  Future<AqiData> fetchAqi(String city) async {
    try {
      // 1. Mencari stasiun berdasarkan nama kota
      final searchUrl = Uri.https(
        'api.waqi.info',
        '/search/',
        {
          'keyword': city,
          'token': _token,
        },
      );

      final searchResponse = await http
          .get(searchUrl)
          .timeout(const Duration(seconds: 10));

      if (searchResponse.statusCode != 200) {
        throw Exception('Server bermasalah');
      }

      final searchJson = jsonDecode(searchResponse.body);

      if (searchJson['status'] != 'ok') {
        throw Exception('Pencarian kota gagal');
      }

      final stations = searchJson['data'] as List;

      if (stations.isEmpty) {
        throw Exception('Stasiun untuk kota "$city" tidak ditemukan');
      }

      // Mengambil stasiun pertama dari hasil pencarian
      final stationId = stations.first['uid'];

      // 2. Mengambil data kualitas udara dari stasiun
      final feedUrl = Uri.https(
        'api.waqi.info',
        '/feed/@$stationId/',
        {
          'token': _token,
        },
      );

      final feedResponse = await http
          .get(feedUrl)
          .timeout(const Duration(seconds: 10));

      if (feedResponse.statusCode != 200) {
        throw Exception('Gagal mengambil data kualitas udara');
      }

      final feedJson = jsonDecode(feedResponse.body);

      if (feedJson['status'] != 'ok') {
        throw Exception('Data kualitas udara tidak tersedia');
      }

      return AqiData.fromJson(feedJson);
    } on TimeoutException {
      throw Exception('Koneksi terlalu lama, coba lagi');
    } on http.ClientException {
      throw Exception('Tidak ada koneksi internet');
    }
  }
}