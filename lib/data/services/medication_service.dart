import 'package:dio/dio.dart';
import '../../core/services/api_service.dart';
import '../models/medication.dart';

class MedicationService {
  final ApiService _apiService = ApiService();

  Future<int?> getPatientIdByUserId(int userId) async {
    try {
      final response = await _apiService.client.get('/Doctor/patients');
      
      if (response.statusCode == 200) {
        final List patients = response.data;

        final myPatientRecord = patients.firstWhere(
          (p) {
            final uId = p['userId']; 
            
            final nestedUid = p['user'] != null ? p['user']['id'] : null;

            return (uId == userId) || (nestedUid == userId);
          },
          orElse: () => null,
        );

        if (myPatientRecord != null) {
          return myPatientRecord['id'];
        }
      }
    } catch (e) {
    }

    return null;
  }

  Future<List<Medication>> getMedications(int patientId) async {
    try {
      final response = await _apiService.client.get('/Medication/list/$patientId');

      if (response.statusCode == 200) {
        final List data = response.data;

        return data.map((e) => Medication.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<bool> markTaken(int medicationId, int doseScheduleId) async {
    try {
      final response = await _apiService.client.post(
        '/Medication/$medicationId/markTaken',
        data: {"doseScheduleId": doseScheduleId},
      );
      
      if (response.statusCode == 200) {
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}