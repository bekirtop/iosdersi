import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../state/side_effect_provider.dart';

class SideEffectPage extends StatefulWidget {
  final int patientId; // Hasta ID'si lazım

  const SideEffectPage({super.key, required this.patientId});

  @override
  State<SideEffectPage> createState() => _SideEffectPageState();
}

class _SideEffectPageState extends State<SideEffectPage> {
  final _descController = TextEditingController();
  String _selectedSeverity = "Hafif"; // Varsayılan

  @override
  void initState() {
    super.initState();
    // Sayfa açılınca geçmişi yükle
    Future.microtask(() => 
      Provider.of<SideEffectProvider>(context, listen: false).fetchSideEffects(widget.patientId)
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SideEffectProvider>(context);

    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text("Yan Etki Bildir", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- FORM ALANI ---
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Nasıl Hissediyorsun?", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _descController,
                    decoration: const InputDecoration(
                      hintText: "Örn: Başım dönüyor, midem bulandı...",
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  const Text("Şiddeti:", style: TextStyle(fontWeight: FontWeight.bold)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: ["Hafif", "Orta", "Şiddetli"].map((severity) {
                      return ChoiceChip(
                        label: Text(severity),
                        selected: _selectedSeverity == severity,
                        selectedColor: severity == "Şiddetli" ? Colors.redAccent : AppConstants.accentColor,
                        onSelected: (selected) {
                          if (selected) setState(() => _selectedSeverity = severity);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.primaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () async {
                        if (_descController.text.isEmpty) return;

                        bool success = await provider.report(
                          widget.patientId, 
                          _descController.text, 
                          _selectedSeverity
                        );

                        if (success && mounted) {
                          _descController.clear();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Doktora iletildi! Geçmiş olsun.")),
                          );
                        }
                      },
                      child: const Text("GÖNDER", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            const Align(
              alignment: Alignment.centerLeft, 
              child: Text("Geçmiş Bildirimler", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))
            ),
            const SizedBox(height: 10),

            // --- LİSTE ALANI ---
            Expanded(
              child: provider.isLoading 
                ? const Center(child: CircularProgressIndicator())
                : provider.sideEffects.isEmpty
                  ? const Center(child: Text("Henüz bir bildirim yok."))
                  : ListView.builder(
                      itemCount: provider.sideEffects.length,
                      itemBuilder: (context, index) {
                        final item = provider.sideEffects[index];
                        final date = DateTime.tryParse(item['date'] ?? '') ?? DateTime.now();
                        
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: Icon(
                              Icons.warning_amber_rounded,
                              color: item['severity'] == "Şiddetli" ? Colors.red : Colors.orange,
                              size: 32,
                            ),
                            title: Text(item['description'] ?? ""),
                            subtitle: Text(DateFormat('dd MMM yyyy - HH:mm').format(date)),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(item['severity'] ?? "", style: const TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}