import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';

class ApiService {
  static const String baseUrl = 'https://equran.id/api/v2';

  Future<ApiResponse<SurahListResponse>> getsurahList() async {
    try {
      // PERUBAHAN: Mengubah '/surah' menjadi '/surat'
      final response = await http.get(Uri.parse('$baseUrl/surat'));

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final apiResponse = ApiResponse.fromJson(
          jsonData,
          (data) => SurahListResponse.fromJson(data as List<dynamic>),
        );
        return apiResponse;
      } else {
        return ApiResponse(
          code: response.statusCode,
          message: 'Failed to load surah list (Status: ${response.statusCode})',
          data: null,
        );
      }
    } catch (e) {
      return ApiResponse(code: 500, message: 'Error: $e', data: null);
    }
  }

  Future<ApiResponse<DetailedSurah>> getsurahDetail(int surahNumber) async {
    try {
      // PERUBAHAN: Mengubah '/surah/' menjadi '/surat/'
      final response = await http.get(Uri.parse('$baseUrl/surat/$surahNumber'));

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final apiResponse = ApiResponse.fromJson(
          jsonData,
          (data) => DetailedSurah.fromJson(data as Map<String, dynamic>),
        );
        return apiResponse;
      } else {
        return ApiResponse(
          code: response.statusCode,
          message: 'Failed to load surah detail (Status: ${response.statusCode})',
          data: null,
        );
      }
    } catch (e) {
      return ApiResponse(code: 500, message: 'Error: $e', data: null);
    }
  }
}