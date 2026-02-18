import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  static const _uuid = Uuid();

  UserProfile _profile = UserProfile.defaults();
  List<MealEntry> _meals = [];
  int _waterCups = 0;
  MealPlan? _currentPlan;
  bool _profileSet = false;
  int _streak = 1;

  UserProfile get profile => _profile;
  List<MealEntry> get meals => _meals;
  int get waterCups => _waterCups;
  MealPlan? get currentPlan => _currentPlan;
  bool get profileSet => _profileSet;
  int get streak => _streak;

  // ── Computed totals (today only) ───────────────────────────────────
  List<MealEntry> get todayMeals {
    final today = DateTime.now();
    return _meals
        .where((m) =>
            m.loggedAt.year == today.year &&
            m.loggedAt.month == today.month &&
            m.loggedAt.day == today.day)
        .toList();
  }

  int get consumedCalories =>
      todayMeals.fold(0, (sum, m) => sum + m.calories);
  double get consumedProtein =>
      todayMeals.fold(0.0, (sum, m) => sum + m.protein);
  double get consumedCarbs =>
      todayMeals.fold(0.0, (sum, m) => sum + m.carbs);
  double get consumedFat =>
      todayMeals.fold(0.0, (sum, m) => sum + m.fat);
  int get remainingCalories => _profile.calorieGoal - consumedCalories;

  double get caloriePercent =>
      (consumedCalories / _profile.calorieGoal).clamp(0.0, 1.0);
  double get proteinPercent =>
      (consumedProtein / _profile.proteinGoal).clamp(0.0, 1.0);
  double get carbPercent =>
      (consumedCarbs / _profile.carbGoal).clamp(0.0, 1.0);
  double get fatPercent =>
      (consumedFat / _profile.fatGoal).clamp(0.0, 1.0);
  double get waterPercent =>
      (_waterCups / _profile.waterGoal).clamp(0.0, 1.0);

  // ── Load from storage ──────────────────────────────────────────────
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    // Profile
    final profileJson = prefs.getString('profile');
    if (profileJson != null) {
      _profile = UserProfile.fromJson(jsonDecode(profileJson));
      _profileSet = true;
    }

    // Meals
    final mealsJson = prefs.getString('meals');
    if (mealsJson != null) {
      final list = jsonDecode(mealsJson) as List;
      _meals = list.map((m) => MealEntry.fromJson(m)).toList();
    }

    // Water
    _waterCups = prefs.getInt('water_${_todayKey()}') ?? 0;

    // Plan
    final planJson = prefs.getString('plan');
    if (planJson != null) {
      try {
        _currentPlan = MealPlan.fromJson(jsonDecode(planJson));
      } catch (_) {}
    }

    // Streak
    _streak = prefs.getInt('streak') ?? 1;

    notifyListeners();
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  // ── Save ───────────────────────────────────────────────────────────
  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile', jsonEncode(_profile.toJson()));
    await prefs.setString(
        'meals', jsonEncode(_meals.map((m) => m.toJson()).toList()));
    await prefs.setInt('water_${_todayKey()}', _waterCups);
    if (_currentPlan != null) {
      await prefs.setString('plan', jsonEncode(_currentPlan!.toJson()));
    }
    await prefs.setInt('streak', _streak);
  }

  // ── Actions ────────────────────────────────────────────────────────
  void setProfile(UserProfile profile) {
    _profile = profile;
    _profileSet = true;
    _save();
    notifyListeners();
  }

  void addMeal(MealEntry meal) {
    _meals.add(meal);
    _save();
    notifyListeners();
  }

  void removeMeal(String id) {
    _meals.removeWhere((m) => m.id == id);
    _save();
    notifyListeners();
  }

  void setWater(int cups) {
    _waterCups = cups.clamp(0, _profile.waterGoal);
    _save();
    notifyListeners();
  }

  void setMealPlan(MealPlan plan) {
    _currentPlan = plan;
    _save();
    notifyListeners();
  }

  void toggleGroceryItem(int index) {
    if (_currentPlan == null) return;
    _currentPlan!.groceryList[index].checked =
        !_currentPlan!.groceryList[index].checked;
    _save();
    notifyListeners();
  }

  MealEntry createMealFromScan(ScanResult scan) {
    return MealEntry(
      id: _uuid.v4(),
      name: scan.title,
      type: _getMealType(),
      calories: scan.totalCalories,
      protein: scan.totalProtein,
      carbs: scan.totalCarbs,
      fat: scan.totalFat,
      emoji: '📸',
      loggedAt: DateTime.now(),
      items: scan.items,
      aiTip: scan.tip,
      healthScore: scan.healthScore,
    );
  }

  String _getMealType() {
    final hour = DateTime.now().hour;
    if (hour < 10) return 'breakfast';
    if (hour < 14) return 'lunch';
    if (hour < 18) return 'snack';
    return 'dinner';
  }
}
