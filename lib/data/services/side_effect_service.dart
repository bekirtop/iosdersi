import 'package:dio/dio.dart';
import '../../core/services/api_service.dart';

class SideEffectService {
  final ApiService _apiService = ApiService();

  // Yan Etki Bildir
  Future<bool> reportSideEffect(int patientId, String description, String severity) async {
    try {
      final response = await _apiService.client.post(
        '/SideEffect/report',
        data: {
          "patientId": patientId,
          "description": description,
          "severity": severity, // "Hafif", "Orta", "Şiddetli"
          "medicationId": null // Şimdilik genel yan etki olsun
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Yan Etki Gönderme Hatası: $e");
      return false;
    }
  }

  // Geçmiş Yan Etkileri Getir
  Future<List<Map<String, dynamic>>> getSideEffects(int patientId) async {
    try {
      final response = await _apiService.client.get('/SideEffect/list/$patientId');
      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } catch (e) {
      print("Yan Etki Listesi Hatası: $e");
      return [];
    }
  }
}