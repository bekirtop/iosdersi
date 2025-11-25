import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';

class ApiService {
  // Dio kütüphanesini yapılandırıyoruz
  final Dio _dio = Dio(BaseOptions(
    baseUrl: AppConstants.baseUrl,
    connectTimeout: const Duration(seconds: 10), // 10 saniye bekle
    receiveTimeout: const Duration(seconds: 10),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));

  ApiService() {
    // Interceptor: Her isteği yakalayıp araya giren yapı
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // 1. Telefonda kayıtlı token var mı bak
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('jwt_token');
        
        // 2. Varsa header'a ekle: "Authorization: Bearer eyJhbGci..."
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        
        print("İstek Gönderiliyor: ${options.path}");
        return handler.next(options); // Yola devam et
      },
      onError: (DioException e, handler) {
        print("API Hatası: ${e.response?.statusCode} - ${e.message}");
        return handler.next(e);
      },
    ));
  }

  // Dışarıdan erişilecek nesne
  Dio get client => _dio;
}