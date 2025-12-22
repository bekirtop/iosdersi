import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/app_theme.dart';
import '../../core/services/api_service.dart';
import '../../data/services/auth_service.dart';
import '../widgets/gradient_header.dart';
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

  Future<void> _fetchProfileData() async {
    try {
      final response = await _api.client.get('/Doctor/patients');
      
      if (response.statusCode == 200) {
        final List patients = response.data;
        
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

  Future<void> _showLogoutDialog() async {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusL),
          ),
          title: Row(
            children: [
              Icon(Icons.logout, color: Colors.red.shade700),
              const SizedBox(width: 12),
              const Text("Çıkış Yap"),
            ],
          ),
          content: const Text(
            "Hesabınızdan çıkış yapmak istediğinize emin misiniz?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("İPTAL"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                await AuthService().logout();
                if (mounted) {
                  Navigator.of(context).pop(); // Dialog'u kapat
                  Navigator.pushAndRemoveUntil(
                    context, 
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                    (route) => false
                  );
                }
              },
              child: const Text("ÇIKIŞ YAP"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: isLoading 
          ? const Center(child: CircularProgressIndicator())
          : patientData == null 
              ? const Center(child: Text("Profil bilgileri bulunamadı."))
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      // Gradient Header
                      Stack(
                        children: [
                          GradientHeader(
                            title: "",
                            height: 240,
                            child: SafeArea(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  // Avatar
                                  Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 3,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 16,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: CircleAvatar(
                                      radius: 48,
                                      backgroundColor: Colors.white,
                                      child: Text(
                                        (patientData?['user']?['fullName'] ?? "U")
                                            .split(' ')
                                            .map((e) => e[0])
                                            .take(2)
                                            .join()
                                            .toUpperCase(),
                                        style: AppTheme.heading1.copyWith(
                                          color: AppTheme.primaryColor,
                                          fontSize: 30,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    patientData?['user']?['fullName'] ?? "Kullanıcı",
                                    style: AppTheme.heading2.copyWith(
                                      color: Colors.white,
                                      fontSize: 20,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "@${patientData?['user']?['username'] ?? ''}",
                                    style: AppTheme.bodyMedium.copyWith(
                                      color: Colors.white.withOpacity(0.9),
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                              ),
                            ),
                          ),
                          // Geri Butonu
                          SafeArea(
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: IconButton(
                                icon: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.arrow_back,
                                    color: Colors.white,
                                  ),
                                ),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Content
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Info Cards
                            Text(
                              "Sağlık Bilgilerim",
                              style: AppTheme.heading3,
                            ),
                            const SizedBox(height: 16),
                            
                            _buildInfoTile(
                              Icons.medical_information,
                              "Teşhis",
                              patientData?['diagnosis'] ?? "Belirtilmemiş",
                            ),
                            _buildInfoTile(
                              Icons.calendar_today,
                              "Taburcu Tarihi",
                              _formatDate(patientData?['dischargeDate']),
                            ),
                            
                            const SizedBox(height: 32),

                            // Logout Button
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.shade600,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppTheme.radiusM,
                                    ),
                                  ),
                                  elevation: 4,
                                ),
                                onPressed: _showLogoutDialog,
                                icon: const Icon(Icons.logout),
                                label: const Text(
                                  "ÇIKIŞ YAP",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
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
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusM),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.caption.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}