class PointModel {
  final double lat;
  final double lng;
  PointModel({required this.lat, required this.lng});

  factory PointModel.fromJson(Map<String, dynamic> json) {
    return PointModel(
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );
  }

  // ✅ Tambahan untuk Challenge 3
  Map<String, dynamic> toJson() => {"lat": lat, "lng": lng};
}

class LahanModel {
  final String id;
  final String kategori;
  final String judul;
  final String keterangan;
  final List<PointModel> points;

  LahanModel({
    required this.id, required this.kategori, required this.judul,
    required this.keterangan, required this.points,
  });

  factory LahanModel.fromJson(Map<String, dynamic> json) {
    return LahanModel(
      id: json['id'],
      kategori: json['kategori'],
      judul: json['judul'],
      keterangan: json['keterangan'],
      points: (json['points'] as List).map((e) => PointModel.fromJson(e)).toList(),
    );
  }

  // ✅ Tambahan untuk Challenge 3
  Map<String, dynamic> toJson() => {
    "id": id,
    "kategori": kategori,
    "judul": judul,
    "keterangan": keterangan,
    "points": points.map((e) => e.toJson()).toList(),
  };
}