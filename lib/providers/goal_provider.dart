import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

enum GoalType {
  steps,
  calories,
  distance,
  workout,
  water,
  sleep,
}

enum GoalPeriod {
  daily,
  weekly,
  monthly,
}

class Goal {
  final String id;
  final String title;
  final GoalType type;
  final GoalPeriod period;
  final double targetValue;
  final double currentValue;
  final DateTime startDate;
  final DateTime endDate;
  final bool isCompleted;

  Goal({
    required this.id,
    required this.title,
    required this.type,
    required this.period,
    required this.targetValue,
    this.currentValue = 0,
    required this.startDate,
    required this.endDate,
    this.isCompleted = false,
  });

  double get progressPercentage {
    if (targetValue <= 0) return 0;
    return (currentValue / targetValue * 100).clamp(0, 100);
  }

  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(startDate) && now.isBefore(endDate);
  }

  int get daysRemaining {
    final now = DateTime.now();
    if (now.isAfter(endDate)) return 0;
    return endDate.difference(now).inDays;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type.index,
      'period': period.index,
      'targetValue': targetValue,
      'currentValue': currentValue,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }

  factory Goal.fromJson(Map<String, dynamic> json) {
    return Goal(
      id: json['id'],
      title: json['title'],
      type: GoalType.values[json['type']],
      period: GoalPeriod.values[json['period']],
      targetValue: json['targetValue'],
      currentValue: json['currentValue'] ?? 0,
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      isCompleted: json['isCompleted'] ?? false,
    );
  }

  Goal copyWith({
    String? id,
    String? title,
    GoalType? type,
    GoalPeriod? period,
    double? targetValue,
    double? currentValue,
    DateTime? startDate,
    DateTime? endDate,
    bool? isCompleted,
  }) {
    return Goal(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      period: period ?? this.period,
      targetValue: targetValue ?? this.targetValue,
      currentValue: currentValue ?? this.currentValue,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  String get typeName {
    switch (type) {
      case GoalType.steps:
        return 'Steps';
      case GoalType.calories:
        return 'Calories';
      case GoalType.distance:
        return 'Distance';
      case GoalType.workout:
        return 'Workouts';
      case GoalType.water:
        return 'Water';
      case GoalType.sleep:
        return 'Sleep';
    }
  }

  String get periodName {
    switch (period) {
      case GoalPeriod.daily:
        return 'Daily';
      case GoalPeriod.weekly:
        return 'Weekly';
      case GoalPeriod.monthly:
        return 'Monthly';
    }
  }

  String get unit {
    switch (type) {
      case GoalType.steps:
        return 'steps';
      case GoalType.calories:
        return 'kcal';
      case GoalType.distance:
        return 'km';
      case GoalType.workout:
        return 'workouts';
      case GoalType.water:
        return 'ml';
      case GoalType.sleep:
        return 'hours';
    }
  }
}

class GoalProvider extends ChangeNotifier {
  List<Goal> _goals = [];

  List<Goal> get goals => _goals;

  List<Goal> get activeGoals {
    return _goals.where((g) => g.isActive && !g.isCompleted).toList();
  }

  List<Goal> get completedGoals {
    return _goals.where((g) => g.isCompleted).toList();
  }

  List<Goal> get expiredGoals {
    return _goals.where((g) => !g.isActive && !g.isCompleted).toList();
  }

  int get activeGoalsCount => activeGoals.length;

  int get completedGoalsCount => completedGoals.length;

  Future<void> loadGoals() async {
    final prefs = await SharedPreferences.getInstance();
    final goalsJson = prefs.getString('goals');
    if (goalsJson != null) {
      final List<dynamic> decoded = jsonDecode(goalsJson);
      _goals = decoded.map((g) => Goal.fromJson(g)).toList();
      _goals.sort((a, b) => b.endDate.compareTo(a.endDate));
    }
    notifyListeners();
  }

  Future<void> addGoal(Goal goal) async {
    _goals.insert(0, goal);
    await _saveGoals();
    notifyListeners();
  }

  Future<void> removeGoal(String id) async {
    _goals.removeWhere((g) => g.id == id);
    await _saveGoals();
    notifyListeners();
  }

  Future<void> updateGoal(Goal goal) async {
    final index = _goals.indexWhere((g) => g.id == goal.id);
    if (index != -1) {
      _goals[index] = goal;
      await _saveGoals();
      notifyListeners();
    }
  }

  Future<void> updateGoalProgress(String id, double progress) async {
    final index = _goals.indexWhere((g) => g.id == id);
    if (index != -1) {
      final goal = _goals[index];
      final updatedGoal = goal.copyWith(
        currentValue: progress,
        isCompleted: progress >= goal.targetValue,
      );
      _goals[index] = updatedGoal;
      await _saveGoals();
      notifyListeners();
    }
  }

  Future<void> _saveGoals() async {
    final prefs = await SharedPreferences.getInstance();
    final goalsJson = jsonEncode(_goals.map((g) => g.toJson()).toList());
    await prefs.setString('goals', goalsJson);
  }

  List<Goal> getGoalsByType(GoalType type) {
    return _goals.where((g) => g.type == type).toList();
  }
}
