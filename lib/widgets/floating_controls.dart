import 'package:flutter/material.dart';
import '../helpers/map_helper.dart';
import 'legend_item.dart';

class FloatingControls extends StatelessWidget {
  final String selectedKategori;
  final Function(String) onKategoriSelected;
  final TileMode selectedTileMode;
  final Function(TileMode) onTileModeSelected;

  const FloatingControls({
    super.key,
    required this.selectedKategori,
    required this.onKategoriSelected,
    required this.selectedTileMode,
    required this.onTileModeSelected,
  });

  @override
  Widget build(BuildContext context) {
    final items = ['Semua', 'Sawah', 'Sawit'];
    return Positioned(
      top: 16,
      left: 16,
      right: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  const Icon(Icons.map_outlined, color: Colors.teal),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Informasi Lahan Sawah & Sawit',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  PopupMenuButton<TileMode>(
                    icon: const Icon(Icons.layers),
                    onSelected: onTileModeSelected,
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: TileMode.osm, child: Text('OpenStreetMap')),
                      PopupMenuItem(value: TileMode.topo, child: Text('OpenTopoMap')),
                      PopupMenuItem(value: TileMode.cartoLight, child: Text('Carto Light')),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(item),
                            selected: selectedKategori == item,
                            onSelected: (_) => onKategoriSelected(item),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      LegendItem(color: Colors.green, label: 'Sawah'),
                      LegendItem(color: Colors.orange, label: 'Sawit'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}