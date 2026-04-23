import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/lahan_model.dart';

class LahanService {
  static Future<List<LahanModel>> loadLahanData() async {
    final raw = await rootBundle.loadString('assets/data/lahan_data.txt');
    final List<dynamic> decoded = json.decode(raw);
    return decoded.map((e) => LahanModel.fromJson(e)).toList();
  }
} 