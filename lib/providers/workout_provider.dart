import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

enum WorkoutType {
  running,
  cycling,
  swimming,
  walking,
  strength,
  yoga,
  hiit,
  stretching,
  other,
}

class Workout {
  final String id;
  final WorkoutType type;
  final DateTime date;
  final int durationMinutes;
  final double caloriesBurned;
  final double distanceKm;
  final String? notes;

  Workout({
    required this.id,
    required this.type,
    required this.date,
    required this.durationMinutes,
    required this.caloriesBurned,
    this.distanceKm = 0,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.index,
      'date': date.toIso8601String(),
      'durationMinutes': durationMinutes,
      'caloriesBurned': caloriesBurned,
      'distanceKm': distanceKm,
      'notes': notes,
    };
  }

  factory Workout.fromJson(Map<String, dynamic> json) {
    return Workout(
      id: json['id'],
      type: WorkoutType.values[json['type']],
      date: DateTime.parse(json['date']),
      durationMinutes: json['durationMinutes'],
      caloriesBurned: json['caloriesBurned'],
      distanceKm: json['distanceKm'] ?? 0,
      notes: json['notes'],
    );
  }

  String get typeName {
    switch (type) {
      case WorkoutType.running:
        return 'Running';
      case WorkoutType.cycling:
        return 'Cycling';
      case WorkoutType.swimming:
        return 'Swimming';
      case WorkoutType.walking:
        return 'Walking';
      case WorkoutType.strength:
        return 'Strength';
      case WorkoutType.yoga:
        return 'Yoga';
      case WorkoutType.hiit:
        return 'HIIT';
      case WorkoutType.stretching:
        return 'Stretching';
      case WorkoutType.other:
        return 'Other';
    }
  }
}

class WorkoutProvider extends ChangeNotifier {
  List<Workout> _workouts = [];

  List<Workout> get workouts => _workouts;

  List<Workout> get todayWorkouts {
    final now = DateTime.now();
    return _workouts.where((w) =>
      w.date.year == now.year && 
      w.date.month == now.month && 
      w.date.day == now.day
    ).toList();
  }

  List<Workout> get weekWorkouts {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    return _workouts.where((w) =>
      w.date.isAfter(weekStart.subtract(const Duration(days: 1)))
    ).toList();
  }

  int get totalWorkoutsThisWeek => weekWorkouts.length;

  int get totalMinutesThisWeek {
    return weekWorkouts.fold(0, (sum, w) => sum + w.durationMinutes);
  }

  double get totalCaloriesThisWeek {
    return weekWorkouts.fold(0.0, (sum, w) => sum + w.caloriesBurned);
  }

  double get totalDistanceThisWeek {
    return weekWorkouts.fold(0.0, (sum, w) => sum + w.distanceKm);
  }

  Future<void> loadWorkouts() async {
    final prefs = await SharedPreferences.getInstance();
    final workoutsJson = prefs.getString('workouts');
    if (workoutsJson != null) {
      final List<dynamic> decoded = jsonDecode(workoutsJson);
      _workouts = decoded.map((w) => Workout.fromJson(w)).toList();
      _workouts.sort((a, b) => b.date.compareTo(a.date));
    }
    notifyListeners();
  }

  Future<void> addWorkout(Workout workout) async {
    _workouts.insert(0, workout);
    await _saveWorkouts();
    notifyListeners();
  }

  Future<void> removeWorkout(String id) async {
    _workouts.removeWhere((w) => w.id == id);
    await _saveWorkouts();
    notifyListeners();
  }

  Future<void> updateWorkout(Workout workout) async {
    final index = _workouts.indexWhere((w) => w.id == workout.id);
    if (index != -1) {
      _workouts[index] = workout;
      await _saveWorkouts();
      notifyListeners();
    }
  }

  Future<void> _saveWorkouts() async {
    final prefs = await SharedPreferences.getInstance();
    final workoutsJson = jsonEncode(_workouts.map((w) => w.toJson()).toList());
    await prefs.setString('workouts', workoutsJson);
  }

  Map<WorkoutType, int> getWorkoutsByType() {
    final Map<WorkoutType, int> result = {};
    for (final workout in _workouts) {
      result[workout.type] = (result[workout.type] ?? 0) + 1;
    }
    return result;
  }
}
