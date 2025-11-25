import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../../core/services/api_service.dart';
import '../../data/services/auth_service.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  final int userId;

  const ProfilePage({super.key, required this.userId});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ApiService _api = ApiService();
  bool isLoading = true;
  Map<String, dynamic>? patientData;

  @override
  void initState() {
    super.initState();
    _fetchProfileData();
  }

  // Kullanıcı bilgilerini ve Teşhisi çekiyoruz
  Future<void> _fetchProfileData() async {
    try {
      // Yine Doctor/patients kapısını kullanıyoruz çünkü orada veriler açık :)
      final response = await _api.client.get('/Doctor/patients');
      
      if (response.statusCode == 200) {
        final List patients = response.data;
        
        // Bizim kullanıcıyı bul
        final myRecord = patients.firstWhere(
          (p) {
             final uId = p['userId'];
             final nestedUid = p['user'] != null ? p['user']['id'] : null;
             return (uId == widget.userId) || (nestedUid == widget.userId);
          },
          orElse: () => null,
        );

        if (mounted) {
          setState(() {
            patientData = myRecord;
            isLoading = false;
          });
        }
      }
    } catch (e) {
      print("Profil Yükleme Hatası: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text("Profilim", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: isLoading 
          ? const Center(child: CircularProgressIndicator())
          : patientData == null 
              ? const Center(child: Text("Profil bilgileri bulunamadı."))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // --- AVATAR VE İSİM ---
                      const CircleAvatar(
                        radius: 50,
                        backgroundColor: AppConstants.primaryColor,
                        child: Icon(Icons.person, size: 60, color: Colors.white),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        patientData?['user']?['fullName'] ?? "Kullanıcı",
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "@${patientData?['user']?['username']}",
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 32),

                      // --- BİLGİ KARTLARI ---
                      _buildInfoTile(Icons.medical_information, "Teşhis", patientData?['diagnosis'] ?? "Belirtilmemiş"),
                      _buildInfoTile(
                        Icons.calendar_today, 
                        "Taburcu Tarihi", 
                        _formatDate(patientData?['dischargeDate'])
                      ),
                      
                      const SizedBox(height: 40),

                      // --- ÇIKIŞ BUTONU ---
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () async {
                            await AuthService().logout();
                            if (mounted) {
                              Navigator.pushAndRemoveUntil(
                                context, 
                                MaterialPageRoute(builder: (_) => const LoginPage()),
                                (route) => false
                              );
                            }
                          },
                          icon: const Icon(Icons.logout, color: Colors.white),
                          label: const Text("ÇIKIŞ YAP", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return "-";
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMMM yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  Widget _buildInfoTile(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Row(
        children: [
          Icon(icon, color: AppConstants.primaryColor, size: 28),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
            ],
          ),
        ],
      ),
    );
  }
}