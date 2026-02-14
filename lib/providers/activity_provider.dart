import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class Activity {
  final String id;
  final DateTime date;
  final int steps;
  final double distanceKm;
  final double caloriesBurned;
  final int activeMinutes;
  final int waterIntakeMl;
  final int sleepMinutes;

  Activity({
    required this.id,
    required this.date,
    this.steps = 0,
    this.distanceKm = 0,
    this.caloriesBurned = 0,
    this.activeMinutes = 0,
    this.waterIntakeMl = 0,
    this.sleepMinutes = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'steps': steps,
      'distanceKm': distanceKm,
      'caloriesBurned': caloriesBurned,
      'activeMinutes': activeMinutes,
      'waterIntakeMl': waterIntakeMl,
      'sleepMinutes': sleepMinutes,
    };
  }

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'],
      date: DateTime.parse(json['date']),
      steps: json['steps'] ?? 0,
      distanceKm: json['distanceKm'] ?? 0,
      caloriesBurned: json['caloriesBurned'] ?? 0,
      activeMinutes: json['activeMinutes'] ?? 0,
      waterIntakeMl: json['waterIntakeMl'] ?? 0,
      sleepMinutes: json['sleepMinutes'] ?? 0,
    );
  }

  Activity copyWith({
    String? id,
    DateTime? date,
    int? steps,
    double? distanceKm,
    double? caloriesBurned,
    int? activeMinutes,
    int? waterIntakeMl,
    int? sleepMinutes,
  }) {
    return Activity(
      id: id ?? this.id,
      date: date ?? this.date,
      steps: steps ?? this.steps,
      distanceKm: distanceKm ?? this.distanceKm,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      activeMinutes: activeMinutes ?? this.activeMinutes,
      waterIntakeMl: waterIntakeMl ?? this.waterIntakeMl,
      sleepMinutes: sleepMinutes ?? this.sleepMinutes,
    );
  }
}

class ActivityProvider extends ChangeNotifier {
  List<Activity> _activities = [];
  Activity? _todayActivity;

  List<Activity> get activities => _activities;

  Activity? get todayActivity => _todayActivity;

  List<Activity> get weekActivities {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    return _activities.where((a) =>
      a.date.isAfter(weekStart.subtract(const Duration(days: 1)))
    ).toList();
  }

  int get totalStepsThisWeek {
    return weekActivities.fold(0, (sum, a) => sum + a.steps);
  }

  double get totalDistanceThisWeek {
    return weekActivities.fold(0.0, (sum, a) => sum + a.distanceKm);
  }

  double get totalCaloriesThisWeek {
    return weekActivities.fold(0.0, (sum, a) => sum + a.caloriesBurned);
  }

  int get totalActiveMinutesThisWeek {
    return weekActivities.fold(0, (sum, a) => sum + a.activeMinutes);
  }

  int get totalWaterThisWeek {
    return weekActivities.fold(0, (sum, a) => sum + a.waterIntakeMl);
  }

  int get totalSleepMinutesThisWeek {
    return weekActivities.fold(0, (sum, a) => sum + a.sleepMinutes);
  }

  Future<void> loadActivities() async {
    final prefs = await SharedPreferences.getInstance();
    final activitiesJson = prefs.getString('activities');
    if (activitiesJson != null) {
      final List<dynamic> decoded = jsonDecode(activitiesJson);
      _activities = decoded.map((a) => Activity.fromJson(a)).toList();
      _activities.sort((a, b) => b.date.compareTo(a.date));
    }
    _updateTodayActivity();
    notifyListeners();
  }

  void _updateTodayActivity() {
    final now = DateTime.now();
    _todayActivity = _activities.firstWhere(
      (a) => a.date.year == now.year && 
             a.date.month == now.month && 
             a.date.day == now.day,
      orElse: () => Activity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        date: now,
      ),
    );
  }

  Future<void> addActivity(Activity activity) async {
    final existingIndex = _activities.indexWhere((a) =>
      a.date.year == activity.date.year &&
      a.date.month == activity.date.month &&
      a.date.day == activity.date.day
    );

    if (existingIndex != -1) {
      _activities[existingIndex] = activity;
    } else {
      _activities.insert(0, activity);
    }
    _activities.sort((a, b) => b.date.compareTo(a.date));
    _updateTodayActivity();
    await _saveActivities();
    notifyListeners();
  }

  Future<void> updateActivity(Activity activity) async {
    final index = _activities.indexWhere((a) => a.id == activity.id);
    if (index != -1) {
      _activities[index] = activity;
      _updateTodayActivity();
      await _saveActivities();
      notifyListeners();
    }
  }

  Future<void> addWater(int amountMl) async {
    if (_todayActivity != null) {
      final updated = _todayActivity!.copyWith(
        waterIntakeMl: _todayActivity!.waterIntakeMl + amountMl,
      );
      await addActivity(updated);
    } else {
      final newActivity = Activity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        date: DateTime.now(),
        waterIntakeMl: amountMl,
      );
      await addActivity(newActivity);
    }
  }

  Future<void> updateSteps(int steps) async {
    final distanceKm = steps * 0.0007;
    final caloriesBurned = steps * 0.04;
    
    if (_todayActivity != null) {
      final updated = _todayActivity!.copyWith(
        steps: steps,
        distanceKm: distanceKm,
        caloriesBurned: caloriesBurned,
      );
      await addActivity(updated);
    } else {
      final newActivity = Activity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        date: DateTime.now(),
        steps: steps,
        distanceKm: distanceKm,
        caloriesBurned: caloriesBurned,
      );
      await addActivity(newActivity);
    }
  }

  Future<void> updateSleep(int sleepMinutes) async {
    if (_todayActivity != null) {
      final updated = _todayActivity!.copyWith(
        sleepMinutes: sleepMinutes,
      );
      await addActivity(updated);
    } else {
      final newActivity = Activity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        date: DateTime.now(),
        sleepMinutes: sleepMinutes,
      );
      await addActivity(newActivity);
    }
  }

  Future<void> _saveActivities() async {
    final prefs = await SharedPreferences.getInstance();
    final activitiesJson = jsonEncode(_activities.map((a) => a.toJson()).toList());
    await prefs.setString('activities', activitiesJson);
  }

  List<Activity> getActivitiesForDateRange(DateTime start, DateTime end) {
    return _activities.where((a) =>
      a.date.isAfter(start.subtract(const Duration(days: 1))) &&
      a.date.isBefore(end.add(const Duration(days: 1)))
    ).toList();
  }
}
