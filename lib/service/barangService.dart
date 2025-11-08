import 'package:http/http.dart' as http;
import 'dart:convert';
import '../model/barangModel.dart';

class BarangService {
  static const String apiUrl = 'http://31.57.178.179:3535/api_flutter/barang';

  static Future<barangmodel?> fetchBarang(String id) async {
    final response = await http.get(Uri.parse('$apiUrl/$id'));

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse != null && jsonResponse is Map<String, dynamic>) {
        return barangmodel.fromJson(jsonResponse);
      } else if (jsonResponse is List && jsonResponse.isNotEmpty) {
        return barangmodel.fromJson(jsonResponse.first);
      }
      return null;
    } else {
      throw Exception('Failed to load barang from API');
    }
  }
}