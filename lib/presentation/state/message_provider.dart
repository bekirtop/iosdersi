import 'package:flutter/material.dart';
import '../../data/models/message.dart';
import '../../data/services/message_service.dart';

class MessageProvider with ChangeNotifier {
  final MessageService _service = MessageService();

  List<Message> _messages = [];
  bool _isLoading = false;

  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;

  // Mesajları Yükle
  Future<void> fetchMessages(int patientId) async {
    _isLoading = true;
    notifyListeners();

    _messages = await _service.getMessages(patientId);
    // Mesajları tarihe göre sıralayalım (Eskiden yeniye)
    _messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));

    _isLoading = false;
    notifyListeners();
  }

  // Mesaj Gönder ve Listeye Ekle
  Future<bool> sendMessage(int senderId, int receiverId, String content) async {
    if (content.trim().isEmpty) return false;

    bool success = await _service.sendMessage(senderId, receiverId, content);
    if (success) {
      // Gönderim başarılıysa ekranı yenilemek için listeyi tekrar çekelim
      // Burada patientId yerine senderId kullanıyoruz çünkü hasta biziz.
      // (Not: API mantığına göre buraya PatientID (4) veya UserID (8) gerekebilir, 
      // deneme yanılma ile bulacağız ama şimdilik UserID gönderiyoruz).
      await fetchMessages(senderId); 
    }
    return success;
  }
}