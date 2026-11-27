// services/admin_service.dart

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io' as io;

import '../models/admin.dart';

class AdminService {
  static const String fileName = 'admins.json';
  static const String webStorageKey = 'admins_json';

  // NIM: 20240801194 → tiga digit terakhir: 194
  // Angka tengah (9) digeser ke belakang → N = 149
  // ID Admin = 792 + 149 = 941
  static const int adminId = 941;

  // ==========================================
  // STORAGE HELPERS
  // ==========================================

  static Future<io.File?> _getLocalFile() async {
    if (kIsWeb) return null;
    final directory = await getApplicationDocumentsDirectory();
    return io.File('${directory.path}/$fileName');
  }

  static Future<List<dynamic>> _readJsonData() async {
    final prefs = await SharedPreferences.getInstance();

    if (kIsWeb) {
      final cachedJson = prefs.getString(webStorageKey);
      if (cachedJson != null && cachedJson.isNotEmpty) {
        try {
          return jsonDecode(cachedJson) as List<dynamic>;
        } catch (_) {}
      }
      await prefs.setString(webStorageKey, jsonEncode(_defaultAdmins));
      return _defaultAdmins;
    }

    try {
      final file = await _getLocalFile();
      if (file != null && await file.exists()) {
        final contents = await file.readAsString();
        if (contents.trim().isNotEmpty) {
          return jsonDecode(contents) as List<dynamic>;
        }
      }
      if (file != null) {
        await file.writeAsString(
          const JsonEncoder.withIndent('  ').convert(_defaultAdmins),
        );
      }
      return _defaultAdmins;
    } catch (_) {
      final prefs2 = await SharedPreferences.getInstance();
      final cachedJson = prefs2.getString(webStorageKey);
      if (cachedJson != null && cachedJson.isNotEmpty) {
        return jsonDecode(cachedJson) as List<dynamic>;
      }
      return _defaultAdmins;
    }
  }

  static Future<void> _writeJsonData(List<dynamic> admins) async {
    final jsonString = const JsonEncoder.withIndent('  ').convert(admins);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(webStorageKey, jsonString);

    if (!kIsWeb) {
      try {
        final file = await _getLocalFile();
        if (file != null) {
          await file.writeAsString(jsonString);
        }
      } catch (e) {
        debugPrint('Gagal menulis file admin lokal: $e');
      }
    }
  }

  // ==========================================
  // CRUD METHODS
  // ==========================================

  /// GET: Mengambil seluruh data Admin
  static Future<List<Admin>> getAdmins() async {
    await Future.delayed(const Duration(milliseconds: 200));
    final data = await _readJsonData();
    return data.map((json) => Admin.fromJson(json as Map<String, dynamic>)).toList();
  }

  /// GET: Mengambil satu data Admin berdasarkan ID
  static Future<Admin> getAdmin(int id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final data = await _readJsonData();

    final found = data.firstWhere(
      (element) => element['id'] == id,
      orElse: () => null,
    );

    if (found != null) {
      return Admin.fromJson(Map<String, dynamic>.from(found));
    }

    throw Exception('Data admin dengan ID $id tidak ditemukan');
  }

  /// DELETE: Menghapus data Admin berdasarkan ID
  static Future<bool> deleteAdmin(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final data = await _readJsonData();

    final index = data.indexWhere((element) => element['id'] == id);
    if (index == -1) return false;

    data.removeAt(index);
    await _writeJsonData(data);
    return true;
  }

  /// Reset data admin ke default
  static Future<void> resetToDefault() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(webStorageKey);

    if (!kIsWeb) {
      try {
        final file = await _getLocalFile();
        if (file != null && await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    }

    await _writeJsonData(_defaultAdmins);
  }

  // ==========================================
  // DEFAULT DATA
  // ==========================================

  static final List<Map<String, dynamic>> _defaultAdmins = [
    {
      'id': 941,
      'name': 'Andika Ferdianto',
      'email': 'andika.ferdianto@admin.ac.id',
      'department': 'Teknologi Informasi',
    },
    {
      'id': 942,
      'name': 'Budi Santoso',
      'email': 'budi.santoso@admin.ac.id',
      'department': 'Sistem Informasi',
    },
    {
      'id': 943,
      'name': 'Citra Dewi',
      'email': 'citra.dewi@admin.ac.id',
      'department': 'Ilmu Komputer',
    },
    {
      'id': 944,
      'name': 'Dian Pratama',
      'email': 'dian.pratama@admin.ac.id',
      'department': 'Teknik Informatika',
    },
    {
      'id': 945,
      'name': 'Eka Susanti',
      'email': 'eka.susanti@admin.ac.id',
      'department': 'Manajemen Informatika',
    },
  ];
}

