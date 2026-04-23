import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

// Import Internal
import '../helpers/map_helper.dart';
import '../models/lahan_model.dart';
import '../services/area_service.dart';
import '../services/lahan_service.dart';
import '../widgets/floating_controls.dart';
import '../widgets/info_card.dart';
import '../widgets/map_section.dart';
import 'statistik_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final MapController _mapController = MapController();
  final LayerHitNotifier<LahanModel> _polygonHitNotifier = ValueNotifier(null);

  List<LahanModel> allLahan = [];
  String selectedKategori = 'Semua';
  TileMode selectedTileMode = TileMode.osm;
  LahanModel? selectedLahan;
  double? selectedAreaM2;

  @override
  void initState() {
    super.initState();
    _loadData();

    _polygonHitNotifier.addListener(() {
      final hitResult = _polygonHitNotifier.value;
      if (hitResult == null || hitResult.hitValues.isEmpty) return;
      _selectLahan(hitResult.hitValues.first);
    });
  }

  @override
  void dispose() {
    _polygonHitNotifier.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final data = await LahanService.loadLahanData();
    setState(() {
      allLahan = data;
    });
  }

  List<LahanModel> get filteredLahan {
    if (selectedKategori == 'Semua') return allLahan;
    return allLahan.where((e) => e.kategori == selectedKategori).toList();
  }

  void _selectLahan(LahanModel lahan) {
    final polygonPoints = lahan.points.map((e) => LatLng(e.lat, e.lng)).toList();
    final area = AreaService.calculateAreaM2(polygonPoints);

    setState(() {
      selectedLahan = lahan;
      selectedAreaM2 = area;
    });

    if (polygonPoints.isNotEmpty) {
      _mapController.move(polygonPoints.first, 17);
    }
  }

  void _clearSelection() {
    setState(() {
      selectedLahan = null;
      selectedAreaM2 = null;
    });
  }

  void _deleteLahan(String id) {
    setState(() {
      allLahan.removeWhere((lahan) => lahan.id == id);
      _clearSelection();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Lahan berhasil dihapus secara lokal")),
    );
  }

  // --- MODIFIKASI CHALLENGE 5: Form Tambah Lahan dengan Status Analisis ---
  void _showAddLahanForm() {
    final judulController = TextEditingController();
    final catatanController = TextEditingController();
    String kategori = 'Sawah';
    bool isProduktif = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder( // Gunakan StatefulBuilder agar Switch bisa berubah
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 20, right: 20, top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Tambah Lahan Baru (Smart Agriculture)",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 15),
              TextField(
                  controller: judulController,
                  decoration: const InputDecoration(labelText: "Nama Lahan", border: OutlineInputBorder())),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: kategori,
                decoration: const InputDecoration(labelText: "Kategori", border: OutlineInputBorder()),
                items: ['Sawah', 'Sawit']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) => kategori = val!,
              ),
              const SizedBox(height: 10),
              // Input Catatan Kondisi (Challenge 5)
              TextField(
                  controller: catatanController,
                  decoration: const InputDecoration(labelText: "Catatan Kondisi Lahan", border: OutlineInputBorder())),
              
              // Switch Status Produktivitas (Challenge 5)
              SwitchListTile(
                title: const Text("Status Produktif"),
                subtitle: Text(isProduktif ? "Lahan dalam kondisi baik" : "Lahan perlu perhatian"),
                value: isProduktif,
                activeColor: Colors.teal,
                onChanged: (val) {
                  setModalState(() => isProduktif = val);
                },
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                  onPressed: () {
                    if (judulController.text.isEmpty) return;
                    final newLahan = LahanModel(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      judul: judulController.text,
                      kategori: kategori,
                      keterangan: "Data manual",
                      isProduktif: isProduktif, // Simpan status
                      catatanKondisi: catatanController.text.isEmpty ? "Kondisi Normal" : catatanController.text,
                      points: [
                        PointModel(lat: 1.1201, lng: 104.0481),
                        PointModel(lat: 1.1205, lng: 104.0485),
                        PointModel(lat: 1.1200, lng: 104.0490)
                      ],
                    );
                    setState(() => allLahan.add(newLahan));
                    Navigator.pop(context);
                  },
                  child: const Text("Simpan Lahan"),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final polygons = MapHelper.buildPolygons(
      lahanList: filteredLahan,
      selectedLahan: selectedLahan,
    );

    return Scaffold(
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "btnAdd",
            backgroundColor: Colors.blue,
            onPressed: _showAddLahanForm,
            child: const Icon(Icons.add_location_alt, color: Colors.white),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: "btnStats",
            backgroundColor: Colors.teal,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => StatistikPage(data: allLahan)),
              );
            },
            child: const Icon(Icons.bar_chart, color: Colors.white),
          ),
        ],
      ),
      body: Stack(
        children: [
          MapSection(
            mapController: _mapController,
            selectedTileMode: selectedTileMode,
            polygons: polygons,
            polygonHitNotifier: _polygonHitNotifier,
            onMapTap: _clearSelection,
          ),

          FloatingControls(
            selectedKategori: selectedKategori,
            onKategoriSelected: (kategori) {
              setState(() {
                selectedKategori = kategori;
                _clearSelection();
              });
            },
            selectedTileMode: selectedTileMode,
            onTileModeSelected: (tileMode) {
              setState(() => selectedTileMode = tileMode);
            },
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: InfoCard(
                selectedLahan: selectedLahan,
                selectedAreaM2: selectedAreaM2,
                onClose: _clearSelection,
                onDelete: () =>
                    _deleteLahan(selectedLahan!.id),
              ),
            ),
          ),
        ],
      ),
    );
  }
}