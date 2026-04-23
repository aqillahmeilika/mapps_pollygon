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

  // Method untuk mengubah Object kembali ke JSON (Challenge 3)
  Map<String, dynamic> toJson() {
    return {
      'lat': lat,
      'lng': lng,
    };
  }
}

class LahanModel {
  final String id;
  final String kategori;
  final String judul;
  final String keterangan;
  final List<PointModel> points;
  
  // --- TAMBAHAN CHALLENGE 5 (Smart Agriculture) ---
  final bool isProduktif; // Menentukan status produktif/tidak
  final String catatanKondisi; // Catatan untuk monitoring lahan

  LahanModel({
    required this.id,
    required this.kategori,
    required this.judul,
    required this.keterangan,
    required this.points,
    this.isProduktif = true, // Default diset true
    this.catatanKondisi = "Kondisi Normal", // Catatan default
  });

  factory LahanModel.fromJson(Map<String, dynamic> json) {
    return LahanModel(
      id: json['id'],
      kategori: json['kategori'],
      judul: json['judul'],
      keterangan: json['keterangan'],
      points: (json['points'] as List)
          .map((e) => PointModel.fromJson(e))
          .toList(),
      // Ambil data dari JSON jika ada, jika tidak gunakan default (Challenge 5)
      isProduktif: json['isProduktif'] ?? true,
      catatanKondisi: json['catatanKondisi'] ?? "Kondisi Normal",
    );
  }

  // Method untuk mengubah Object kembali ke JSON (Challenge 3 & 5)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kategori': kategori,
      'judul': judul,
      'keterangan': keterangan,
      'isProduktif': isProduktif,
      'catatanKondisi': catatanKondisi,
      'points': points.map((e) => e.toJson()).toList(),
    };
  }
}