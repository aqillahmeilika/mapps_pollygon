import 'package:latlong2/latlong.dart';
import 'package:maps_toolkit/maps_toolkit.dart' as mp;

class AreaService {
  static double calculateAreaM2(List<LatLng> points) {
    final converted = points
        .map((e) => mp.LatLng(e.latitude, e.longitude))
        .toList();
    return mp.SphericalUtil.computeArea(converted).toDouble();
  }

  static double toHectare(double areaM2) {
    return areaM2 / 10000;
  }
}