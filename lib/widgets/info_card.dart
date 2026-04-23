import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:share_plus/share_plus.dart'; 
import 'package:url_launcher/url_launcher.dart'; 
import '../models/lahan_model.dart';
import '../services/area_service.dart';

class InfoCard extends StatelessWidget {
  final LahanModel? selectedLahan;
  final double? selectedAreaM2;
  final VoidCallback onClose;
  final VoidCallback? onDelete; 

  const InfoCard({
    super.key,
    this.selectedLahan,
    this.selectedAreaM2,
    required this.onClose,
    this.onDelete, 
  });

  Future<void> _openGoogleMaps(double lat, double lng) async {
    final Uri url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Tidak dapat membuka Google Maps');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (selectedLahan == null || selectedAreaM2 == null) {
      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Row(
          children: [
            Icon(Icons.info_outline, color: Colors.teal),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                "Ketuk area lahan pada peta untuk melihat informasi.",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      );
    }

    final double ha = AreaService.toHectare(selectedAreaM2!);
    
    final String detailText = 
        "Nama Lahan: ${selectedLahan!.judul}\n"
        "Kategori: ${selectedLahan!.kategori}\n"
        "Status: ${selectedLahan!.isProduktif ? "Produktif" : "Tidak Produktif"}\n"
        "Luas: ${selectedAreaM2!.toStringAsFixed(2)} m² (${ha.toStringAsFixed(4)} ha)\n"
        "Catatan: ${selectedLahan!.catatanKondisi}";

    final String koordinatText = selectedLahan!.points
        .map((p) => "[${p.lat}, ${p.lng}]")
        .join(", ");

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.16),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 5,
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.grey.shade300,
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selectedLahan!.judul,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    // ✅ TAMBAHAN CHALLENGE 5: Label Status Produktivitas
                    Row(
                      children: [
                        Icon(
                          selectedLahan!.isProduktif ? Icons.check_circle : Icons.error,
                          color: selectedLahan!.isProduktif ? Colors.green : Colors.red,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          selectedLahan!.isProduktif ? "Produktif" : "Tidak Produktif",
                          style: TextStyle(
                            color: selectedLahan!.isProduktif ? Colors.green : Colors.red,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      "${selectedAreaM2!.toStringAsFixed(2)} m² / ${ha.toStringAsFixed(4)} ha",
                      style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: onClose,
              ),
            ],
          ),
          const Divider(height: 16),
          // ✅ TAMBAHAN CHALLENGE 5: Tampilkan Catatan Kondisi Lahan
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Catatan: ${selectedLahan!.catatanKondisi}",
              style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              ActionChip(
                avatar: const Icon(Icons.copy, size: 16),
                label: const Text("Copy"),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: detailText));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Info lahan disalin!")),
                  );
                },
              ),
              ActionChip(
                avatar: const Icon(Icons.share, size: 16),
                label: const Text("Share"),
                onPressed: () => Share.share(detailText),
              ),
              ActionChip(
                avatar: const Icon(Icons.location_on, size: 16),
                label: const Text("Koordinat"),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text("Titik Koordinat"),
                      content: SingleChildScrollView(child: Text(koordinatText)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Tutup"),
                        ),
                      ],
                    ),
                  );
                },
              ),
              ActionChip(
                avatar: const Icon(Icons.map, size: 16),
                label: const Text("Google Maps"),
                backgroundColor: Colors.teal.shade50,
                onPressed: () => _openGoogleMaps(
                  selectedLahan!.points.first.lat,
                  selectedLahan!.points.first.lng,
                ),
              ),
              ActionChip(
                avatar: const Icon(Icons.delete_forever, size: 16, color: Colors.red),
                label: const Text("Hapus", style: TextStyle(color: Colors.red)),
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}