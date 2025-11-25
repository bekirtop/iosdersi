import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:jwt_decoder/jwt_decoder.dart'; // Token okuyucu
import '../../core/services/api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  // Giriş Yapma Fonksiyonu
  Future<bool> login(String username, String password) async {
    try {
      print("Login isteği atılıyor: $username"); 

      final response = await _apiService.client.post(
        '/Auth/login',
        data: {
          'username': username,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        // Token'ı al (Bazen düz string, bazen JSON gelir, ikisini de dener)
        final token = response.data is Map 
            ? response.data['token'] 
            : response.data.toString();

        // Token'ı hafızaya kaydet
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', token);
        
        // --- İŞTE MERAK ETTİĞİMİZ KISIM BURASI ---
        // Token'ın şifresini çözüp içinde ne var ekrana basıyoruz
        Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
        print("\n\n🕵️ 🕵️ 🕵️ TOKEN İÇERİĞİ (BUNU BANA AT): $decodedToken \n\n");
        // -----------------------------------------

        return true;
      } else {
        return false;
      }
    } catch (e) {
      print("Login Hatası: $e");
      return false;
    }
  }

  // Çıkış Yapma
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
  }
}