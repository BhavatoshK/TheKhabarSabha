import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';

/// App settings: theme, font size, TTS speed, notifications
class SettingsModel extends ChangeNotifier {
  late SharedPreferences _p;

  ThemeMode themeMode = ThemeMode.system;
  double fontScale = 1.0; // 0.8 – 1.6
  double ttsRate = 0.5; // 0.3 – 0.8
  bool notifications = true;

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    themeMode = ThemeMode.values[_p.getInt('theme') ?? 0];
    fontScale = _p.getDouble('font') ?? 1.0;
    ttsRate = _p.getDouble('tts_rate') ?? 0.5;
    notifications = _p.getBool('notif') ?? true;
  }

  void setTheme(ThemeMode m) {
    themeMode = m;
    _p.setInt('theme', m.index);
    notifyListeners();
  }

  void setFont(double v) {
    fontScale = v.clamp(0.8, 1.6);
    _p.setDouble('font', fontScale);
    notifyListeners();
  }

  void bumpFont(double delta) => setFont(fontScale + delta);

  void setTtsRate(double v) {
    ttsRate = v;
    _p.setDouble('tts_rate', v);
    notifyListeners();
  }

  void setNotifications(bool v) {
    notifications = v;
    _p.setBool('notif', v);
    notifyListeners();
  }
}

/// Saved khabrein – poora content save hota hai, offline bhi padh sakte hain
class BookmarksModel extends ChangeNotifier {
  late SharedPreferences _p;
  final List<Post> items = [];

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    final raw = _p.getString('bookmarks');
    if (raw != null) {
      try {
        items.addAll((jsonDecode(raw) as List)
            .map((e) => Post.fromJson(Map<String, dynamic>.from(e as Map))));
      } catch (_) {}
    }
  }

  bool isSaved(int id) => items.any((p) => p.id == id);

  void toggle(Post p) {
    if (isSaved(p.id)) {
      items.removeWhere((x) => x.id == p.id);
    } else {
      items.insert(0, p);
    }
    _save();
    notifyListeners();
  }

  void remove(int id) {
    items.removeWhere((x) => x.id == id);
    _save();
    notifyListeners();
  }

  void _save() =>
      _p.setString('bookmarks', jsonEncode(items.map((e) => e.toJson()).toList()));
}
