import 'package:dio/dio.dart';
import '../../core/services/api_service.dart';
import '../models/medication.dart';

class MedicationService {
  final ApiService _apiService = ApiService();

  // 1. ADIM: User ID'den Gerçek Patient ID'yi bul
  Future<int?> getPatientIdByUserId(int userId) async {
    try {
      print("🔍 Kimlik tespiti yapılıyor (UserID: $userId)...");

      // TAKTİK DEĞİŞİKLİĞİ: 
      // /api/Patient yerine /api/Doctor/patients kullanıyoruz.
      // Çünkü DoctorController, UserId bilgisini gizlemiyor!
      final response = await _apiService.client.get('/Doctor/patients');
      
      if (response.statusCode == 200) {
        final List patients = response.data;
        print("📦 Sistemdeki toplam hasta sayısı: ${patients.length}");

        // Şimdi gerçek bir arama yapabiliriz
        final myPatientRecord = patients.firstWhere(
          (p) {
            // Backend'den gelen veri yapısını kontrol et
            final uId = p['userId']; 
            
            // User objesi içinde de olabilir
            final nestedUid = p['user'] != null ? p['user']['id'] : null;

            return (uId == userId) || (nestedUid == userId);
          },
          orElse: () => null,
        );

        if (myPatientRecord != null) {
          print("✅ EŞLEŞME BAŞARILI! Hasta Numaranız: ${myPatientRecord['id']}");
          return myPatientRecord['id'];
        }
      }
    } catch (e) {
      print("Hasta ID Bulma Hatası: $e");
    }
    print("❌ Sistemde bu kullanıcıya ait hasta kaydı bulunamadı.");
    return null;
  }

  // 2. ADIM: İlaçları Getir
  Future<List<Medication>> getMedications(int patientId) async {
    try {
      // Doğru ID ile ilaçları istiyoruz
      final response = await _apiService.client.get('/Medication/list/$patientId');

      if (response.statusCode == 200) {
        final List data = response.data;
        print("💊 Bulunan İlaçlar: ${data.length} adet");
        return data.map((e) => Medication.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print("İlaç Çekme Hatası: $e");
      return [];
    }
  }

  // İlacı "Aldım" Diye İşaretle
  Future<bool> markTaken(int medicationId, int doseScheduleId) async {
    try {
      final response = await _apiService.client.post(
        '/Medication/$medicationId/markTaken',
        data: {"doseScheduleId": doseScheduleId},
      );
      
      if (response.statusCode == 200) {
        print("✅ Doz alındı olarak işaretlendi!");
        return true;
      }
      return false;
    } catch (e) {
      print("Doz işaretleme hatası: $e");
      return false;
    }
  }
}