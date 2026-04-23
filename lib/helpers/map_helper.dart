import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/lahan_model.dart';

enum TileMode { osm, topo, cartoLight }

class MapHelper {
  static String getTileUrl(TileMode mode) {
    switch (mode) {
      case TileMode.osm: return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
      case TileMode.topo: return 'https://{s}.tile.opentopomap.org/{z}/{x}/{y}.png';
      case TileMode.cartoLight: return 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png';
    }
  }

  static String getTileAttribution(TileMode mode) {
    switch (mode) {
      case TileMode.osm: return 'OpenStreetMap contributors';
      case TileMode.topo: return 'OpenTopoMap contributors';
      case TileMode.cartoLight: return 'CARTO / OpenStreetMap contributors';
    }
  }

  static Color getFillColor(String kategori) {
    return kategori == 'Sawah' 
      ? Colors.green.withOpacity(0.35) 
      : Colors.orange.withOpacity(0.35);
  }

  static Color getBorderColor(String kategori) {
    return kategori == 'Sawah' ? Colors.green.shade800 : Colors.deepOrange.shade700;
  }

  static List<Polygon<LahanModel>> buildPolygons({
    required List<LahanModel> lahanList,
    required LahanModel? selectedLahan,
  }) {
    return lahanList.map((lahan) {
      final isSelected = selectedLahan?.id == lahan.id;
      return Polygon<LahanModel>(
        points: lahan.points.map((p) => LatLng(p.lat, p.lng)).toList(),
        color: getFillColor(lahan.kategori),
        borderColor: isSelected ? Colors.white : getBorderColor(lahan.kategori),
        borderStrokeWidth: isSelected ? 4 : 3,
        label: lahan.judul,
        labelStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        hitValue: lahan,
      );
    }).toList();
  }
} 