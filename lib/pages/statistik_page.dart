import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:latlong2/latlong.dart';

import '../models/lahan_model.dart';
import '../services/area_service.dart';

class StatistikPage extends StatelessWidget {
  final List<LahanModel> data;

  const StatistikPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    // --- Logic Perhitungan Dasar ---
    final int jumlahSawah = data.where((e) => e.kategori == 'Sawah').length;
    final int jumlahSawit = data.where((e) => e.kategori == 'Sawit').length;

    // --- CHALLENGE 5: Logika Analisis Produktivitas ---
    final int jmlProduktif = data.where((e) => e.isProduktif).length;
    final int jmlTidakProduktif = data.length - jmlProduktif;

    double luasSawah = 0;
    double luasSawit = 0;

    for (var lahan in data) {
      final points = lahan.points.map((e) => LatLng(e.lat, e.lng)).toList();
      final luas = AreaService.calculateAreaM2(points);

      if (lahan.kategori == 'Sawah') {
        luasSawah += luas;
      } else if (lahan.kategori == 'Sawit') {
        luasSawit += luas;
      }
    }

    // CHALLENGE 5: Perhitungan Total Luas Seluruh Area
    double totalLuasGlobal = luasSawah + luasSawit;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Analisis & Statistik Lahan"),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- RINGKASAN GLOBAL (Challenge 5) ---
            _buildHeader("Analisis Smart Agriculture"),
            const SizedBox(height: 10),
            _buildAnalysisCard(jmlProduktif, jmlTidakProduktif, totalLuasGlobal),
            
            const SizedBox(height: 30),

            _buildHeader("Perbandingan Jumlah Lahan"),
            const SizedBox(height: 10),
            _buildPieChart(jumlahSawah, jumlahSawit),
            
            const SizedBox(height: 30),
            
            _buildHeader("Total Luas per Kategori (m²)"),
            const SizedBox(height: 10),
            _buildBarChart(luasSawah, luasSawit),
            
            const SizedBox(height: 30),
            
            _buildSummaryCard(
              jumlahSawah, 
              jumlahSawit, 
              luasSawah, 
              luasSawit
            ),
          ],
        ),
      ),
    );
  }

  // --- Widget Components Baru untuk Challenge 5 ---

  Widget _buildAnalysisCard(int produktif, int tidak, double totalLuas) {
    return Card(
      color: Colors.teal.shade50,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildAnalysisItem("Produktif", produktif.toString(), Colors.green),
                _buildAnalysisItem("Perlu Pantau", tidak.toString(), Colors.red),
              ],
            ),
            const Divider(height: 25),
            Text(
              "Total Akumulasi Luas Seluruh Area:",
              style: TextStyle(color: Colors.teal.shade800, fontSize: 13),
            ),
            Text(
              "${totalLuas.toStringAsFixed(2)} m²",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysisItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
      ],
    );
  }

  // --- Widget Components Eksisting (Dirapikan) ---

  Widget _buildHeader(String title) {
    return Text(
      title,
      textAlign: TextAlign.left,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
    );
  }

  Widget _buildPieChart(int sawah, int sawit) {
    return SizedBox(
      height: 180,
      child: PieChart(
        PieChartData(
          sectionsSpace: 4,
          centerSpaceRadius: 35,
          sections: [
            PieChartSectionData(
              value: sawah.toDouble(),
              color: Colors.green,
              title: "Sawah\n$sawah",
              radius: 50,
              titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
            ),
            PieChartSectionData(
              value: sawit.toDouble(),
              color: Colors.orange,
              title: "Sawit\n$sawit",
              radius: 50,
              titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarChart(double luasSawah, double luasSawit) {
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: (luasSawah > luasSawit ? luasSawah : luasSawit) * 1.3,
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: [
            BarChartGroupData(
              x: 0,
              barRods: [BarChartRodData(toY: luasSawah, color: Colors.green, width: 30, borderRadius: BorderRadius.circular(4))],
            ),
            BarChartGroupData(
              x: 1,
              barRods: [BarChartRodData(toY: luasSawit, color: Colors.orange, width: 30, borderRadius: BorderRadius.circular(4))],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(int jSawah, int jSawit, double lSawah, double lSawit) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildSummaryRow("Total Lokasi Sawah", "$jSawah"),
            _buildSummaryRow("Total Lokasi Sawit", "$jSawit"),
            const Divider(height: 20),
            _buildSummaryRow("Luas Sawah", "${lSawah.toStringAsFixed(2)} m²"),
            _buildSummaryRow("Luas Sawit", "${lSawit.toStringAsFixed(2)} m²"),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}