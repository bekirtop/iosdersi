import 'package:flutter/material.dart';
import '../../data/models/message.dart';
import '../../data/services/message_service.dart';

class MessageProvider with ChangeNotifier {
  final MessageService _service = MessageService();

  List<Message> _messages = [];
  bool _isLoading = false;

  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;

  Future<void> fetchMessages(int userId) async {
    _isLoading = true;
    notifyListeners();

    _messages = await _service.getMessages(userId);
    _messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> sendMessage(int senderId, int receiverId, String content) async {
    if (content.trim().isEmpty) return false;

    bool success = await _service.sendMessage(senderId, receiverId, content);
    if (success) {
      await fetchMessages(senderId); 
    }
    return success;
  }
}