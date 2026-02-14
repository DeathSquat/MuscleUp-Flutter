import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProvider extends ChangeNotifier {
  String _name = 'User';
  double _weight = 70.0;
  double _height = 170.0;
  int _age = 25;
  String _gender = 'Male';
  int _dailyStepGoal = 10000;
  int _dailyCalorieGoal = 2000;
  int _dailyWaterGoal = 2000;

  String get name => _name;
  double get weight => _weight;
  double get height => _height;
  int get age => _age;
  String get gender => _gender;
  int get dailyStepGoal => _dailyStepGoal;
  int get dailyCalorieGoal => _dailyCalorieGoal;
  int get dailyWaterGoal => _dailyWaterGoal;

  double get bmi {
    if (_height <= 0) return 0;
    final heightInMeters = _height / 100;
    return _weight / (heightInMeters * heightInMeters);
  }

  String get bmiCategory {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Overweight';
    return 'Obese';
  }

  Future<void> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    _name = prefs.getString('user_name') ?? 'User';
    _weight = prefs.getDouble('user_weight') ?? 70.0;
    _height = prefs.getDouble('user_height') ?? 170.0;
    _age = prefs.getInt('user_age') ?? 25;
    _gender = prefs.getString('user_gender') ?? 'Male';
    _dailyStepGoal = prefs.getInt('daily_step_goal') ?? 10000;
    _dailyCalorieGoal = prefs.getInt('daily_calorie_goal') ?? 2000;
    _dailyWaterGoal = prefs.getInt('daily_water_goal') ?? 2000;
    notifyListeners();
  }

  Future<void> updateUserData({
    String? name,
    double? weight,
    double? height,
    int? age,
    String? gender,
    int? dailyStepGoal,
    int? dailyCalorieGoal,
    int? dailyWaterGoal,
  }) async {
    if (name != null) _name = name;
    if (weight != null) _weight = weight;
    if (height != null) _height = height;
    if (age != null) _age = age;
    if (gender != null) _gender = gender;
    if (dailyStepGoal != null) _dailyStepGoal = dailyStepGoal;
    if (dailyCalorieGoal != null) _dailyCalorieGoal = dailyCalorieGoal;
    if (dailyWaterGoal != null) _dailyWaterGoal = dailyWaterGoal;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', _name);
    await prefs.setDouble('user_weight', _weight);
    await prefs.setDouble('user_height', _height);
    await prefs.setInt('user_age', _age);
    await prefs.setString('user_gender', _gender);
    await prefs.setInt('daily_step_goal', _dailyStepGoal);
    await prefs.setInt('daily_calorie_goal', _dailyCalorieGoal);
    await prefs.setInt('daily_water_goal', _dailyWaterGoal);

    notifyListeners();
  }
}
