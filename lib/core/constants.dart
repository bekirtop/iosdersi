import 'package:flutter/material.dart';

class AppConstants {
  // Emülatör için: 'http://10.0.2.2:5000/api'
  // Gerçek cihaz ve bilgisayar aynı Wi-Fi'daysa bilgisayarın IP'si: 'http://192.168.1.XX:5000/api'
  static const String baseUrl = 'http://localhost:5018/api';

  // Renk Paleti (Tasarımına uygun)
  static const Color primaryColor = Color(0xFF2A73FF); // Mavi
  static const Color accentColor = Color(0xFF1EC99F);  // Yeşil
  static const Color backgroundColor = Color(0xFFF4F6FA); // Arka Plan
  static const Color textDark = Color(0xFF1A1A1A);
}