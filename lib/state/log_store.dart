import 'dart:math';

import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../data/models/activity_log.dart';
import '../data/repositories/log_repository.dart';

class LogStore extends ChangeNotifier {
  final _repo = LogRepository();

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  final List<ActivityLog> _logs = [];
  List<ActivityLog> get logs => List.unmodifiable(_logs);

  bool _ready = false;
  bool get ready => _ready;

  Future<void> init() async {
    _logs
      ..clear()
      ..addAll(await _repo.load());

    if (_logs.isEmpty) {
      // seed with a few demo entries
      final now = DateTime.now();
      _logs.addAll([
        ActivityLog(
          id: _id(),
          timestamp: now.subtract(const Duration(hours: 3)),
          category: ActivityCategory.electricity,
          amount: 6.2,
          carbonKg: 6.2 * AppConstants.electricityKgCo2PerKwh,
          note: 'Home office + kitchen',
        ),
        ActivityLog(
          id: _id(),
          timestamp: now.subtract(const Duration(days: 1, hours: 1)),
          category: ActivityCategory.transport,
          amount: 14.5,
          carbonKg: 14.5 * AppConstants.transportKgCo2PerKm,
          note: 'Commute (carpool)',
        ),
        ActivityLog(
          id: _id(),
          timestamp: now.subtract(const Duration(days: 2, hours: 2)),
          category: ActivityCategory.cloud,
          amount: 3.0,
          carbonKg: 3.0 * AppConstants.cloudKgCo2PerComputeHour,
          note: 'CI builds + staging',
        ),
      ]);
      await _repo.save(_logs);
    }

    _ready = true;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  Future<void> add(ActivityLog log) async {
    _logs.insert(0, log);
    await _repo.save(_logs);
    notifyListeners();
  }

  Future<void> remove(String id) async {
    _logs.removeWhere((e) => e.id == id);
    await _repo.save(_logs);
    notifyListeners();
  }

  Future<void> clearAll() async {
    _logs.clear();
    await _repo.clear();
    notifyListeners();
  }

  double get totalCarbonKg => _logs.fold(0, (s, e) => s + e.carbonKg);

  double get totalEnergyKwh {
    return _logs
        .where((e) =>
            e.category == ActivityCategory.electricity ||
            e.category == ActivityCategory.gas ||
            e.category == ActivityCategory.device)
        .fold(0, (s, e) => s + e.amount);
  }

  Map<ActivityCategory, double> get carbonByCategory {
    final map = <ActivityCategory, double>{
      for (final c in ActivityCategory.values) c: 0,
    };
    for (final e in _logs) {
      map[e.category] = (map[e.category] ?? 0) + e.carbonKg;
    }
    return map;
  }

  static String _id() {
    final r = Random();
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    return List.generate(10, (_) => chars[r.nextInt(chars.length)]).join();
  }
}
