import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../helpers/map_helper.dart';
import '../models/lahan_model.dart';

class MapSection extends StatelessWidget {
final MapController mapController;
final TileMode selectedTileMode;
final List<Polygon<LahanModel>> polygons;
final LayerHitNotifier<LahanModel> polygonHitNotifier;
final VoidCallback onMapTap;

const MapSection({
super.key,
required this.mapController,
required this.selectedTileMode,
required this.polygons,
required this.polygonHitNotifier,
required this.onMapTap,
});

@override
Widget build(BuildContext context) {
return FlutterMap(
mapController: mapController,
options: MapOptions(
initialCenter: const LatLng(1.1208, 104.0465),
initialZoom: 16,
onTap: (tapPosition, latlng) {
onMapTap();
},
),
children: [
TileLayer(
urlTemplate: MapHelper.getTileUrl(selectedTileMode),
userAgentPackageName: 'com.example.flutter_polymaps',
),
PolygonLayer<LahanModel>(
polygons: polygons,
hitNotifier: polygonHitNotifier,
),
],
);
}
}
