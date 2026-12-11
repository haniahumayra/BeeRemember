import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

/// Penyimpanan sesi lokal menggunakan SharedPreferences (JSON).
class SessionStore extends ChangeNotifier {
  SessionStore._();
  static final instance = SessionStore._();

  static const _storageKey = 'beeremember_sessions_v1';

  final List<Session> _sessions = [];
  List<Session> get sessions => List.unmodifiable(_sessions);

  /// Muat semua sesi yang tersimpan di perangkat.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final list = jsonDecode(raw) as List;
      _sessions
        ..clear()
        ..addAll(
          list.map((e) => Session.fromJson(e as Map<String, dynamic>)),
        );
      notifyListeners();
    } catch (_) {
      // Abaikan jika data korup; mulai dari daftar kosong.
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_sessions.map((s) => s.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  void add(Session s) {
    _sessions.insert(0, s);
    notifyListeners();
    _save();
  }

  void update() {
    notifyListeners();
    _save();
  }

  void remove(String id) {
    _sessions.removeWhere((s) => s.id == id);
    notifyListeners();
    _save();
  }

  void clear() {
    _sessions.clear();
    notifyListeners();
    _save();
  }
}
