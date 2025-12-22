import 'package:dio/dio.dart';
import '../../core/services/api_service.dart';
import '../models/message.dart';

class MessageService {
  final ApiService _apiService = ApiService();

  // Mesajları Getir (User ID ile)
  Future<List<Message>> getMessages(int userId) async {
    try {
      // Backend'de /list/{userId} endpointi var - Message tablosu User ID kullanıyor
      final response = await _apiService.client.get('/Message/list/$userId');
      
      if (response.statusCode == 200) {
        final List data = response.data;
        return data.map((e) => Message.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print("Mesaj Getirme Hatası: $e");
      return [];
    }
  }

  // Mesaj Gönder
  Future<bool> sendMessage(int senderId, int receiverId, String content) async {
    try {
      final response = await _apiService.client.post(
        '/Message/send',
        data: {
          "senderId": senderId,
          "receiverId": receiverId,
          "content": content
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Mesaj Gönderme Hatası: $e");
      return false;
    }
  }
}