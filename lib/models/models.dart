import 'dart:convert';

// ── Meal Log Entry ─────────────────────────────────────────────────────
class MealEntry {
  final String id;
  final String name;
  final String type; // breakfast, lunch, dinner, snack
  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final String emoji;
  final DateTime loggedAt;
  final List<FoodItem> items;
  final String? imagePath;
  final String? aiTip;
  final int? healthScore;

  MealEntry({
    required this.id,
    required this.name,
    required this.type,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.fiber = 0,
    required this.emoji,
    required this.loggedAt,
    this.items = const [],
    this.imagePath,
    this.aiTip,
    this.healthScore,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'fiber': fiber,
        'emoji': emoji,
        'loggedAt': loggedAt.toIso8601String(),
        'items': items.map((i) => i.toJson()).toList(),
        'imagePath': imagePath,
        'aiTip': aiTip,
        'healthScore': healthScore,
      };

  factory MealEntry.fromJson(Map<String, dynamic> json) => MealEntry(
        id: json['id'],
        name: json['name'],
        type: json['type'],
        calories: json['calories'],
        protein: (json['protein'] as num).toDouble(),
        carbs: (json['carbs'] as num).toDouble(),
        fat: (json['fat'] as num).toDouble(),
        fiber: (json['fiber'] as num?)?.toDouble() ?? 0,
        emoji: json['emoji'],
        loggedAt: DateTime.parse(json['loggedAt']),
        items: (json['items'] as List?)?.map((i) => FoodItem.fromJson(i)).toList() ?? [],
        imagePath: json['imagePath'],
        aiTip: json['aiTip'],
        healthScore: json['healthScore'],
      );
}

// ── Single Food Item ───────────────────────────────────────────────────
class FoodItem {
  final String name;
  final String portion;
  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final String? notes;

  FoodItem({
    required this.name,
    required this.portion,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.fiber = 0,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'portion': portion,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'fiber': fiber,
        'notes': notes,
      };

  factory FoodItem.fromJson(Map<String, dynamic> json) => FoodItem(
        name: json['name'],
        portion: json['portion'] ?? '',
        calories: json['calories'],
        protein: (json['protein'] as num).toDouble(),
        carbs: (json['carbs'] as num).toDouble(),
        fat: (json['fat'] as num).toDouble(),
        fiber: (json['fiber'] as num?)?.toDouble() ?? 0,
        notes: json['notes'],
      );
}

// ── User Profile ───────────────────────────────────────────────────────
class UserProfile {
  final String name;
  final int age;
  final double weight; // kg
  final double height; // cm
  final String goal; // lose, maintain, gain
  final String activity; // sedentary, light, moderate, active
  final String diet; // balanced, high-protein, low-carb, vegetarian, vegan, keto
  final int calorieGoal;
  final int proteinGoal;
  final int carbGoal;
  final int fatGoal;
  final int waterGoal; // cups

  UserProfile({
    required this.name,
    required this.age,
    required this.weight,
    required this.height,
    required this.goal,
    required this.activity,
    required this.diet,
    required this.calorieGoal,
    required this.proteinGoal,
    required this.carbGoal,
    required this.fatGoal,
    this.waterGoal = 8,
  });

  factory UserProfile.defaults() => UserProfile(
        name: 'You',
        age: 30,
        weight: 70,
        height: 175,
        goal: 'maintain',
        activity: 'moderate',
        diet: 'balanced',
        calorieGoal: 2000,
        proteinGoal: 150,
        carbGoal: 200,
        fatGoal: 65,
        waterGoal: 8,
      );

  static UserProfile calculate({
    required String name,
    required int age,
    required double weight,
    required double height,
    required String goal,
    required String activity,
    required String diet,
  }) {
    // Mifflin-St Jeor formula (male default, close enough for estimation)
    double bmr = 10 * weight + 6.25 * height - 5 * age + 5;
    final actMultiplier = {
      'sedentary': 1.2,
      'light': 1.375,
      'moderate': 1.55,
      'active': 1.725,
    };
    double tdee = bmr * (actMultiplier[activity] ?? 1.55);
    if (goal == 'lose') tdee -= 400;
    if (goal == 'gain') tdee += 300;

    final calories = tdee.round();
    final protein = (weight * 1.8).round();
    final fat = ((calories * 0.25) / 9).round();
    final carbs = ((calories - protein * 4 - fat * 9) / 4).round();

    return UserProfile(
      name: name,
      age: age,
      weight: weight,
      height: height,
      goal: goal,
      activity: activity,
      diet: diet,
      calorieGoal: calories,
      proteinGoal: protein,
      carbGoal: carbs.clamp(0, 9999),
      fatGoal: fat,
      waterGoal: 8,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'age': age,
        'weight': weight,
        'height': height,
        'goal': goal,
        'activity': activity,
        'diet': diet,
        'calorieGoal': calorieGoal,
        'proteinGoal': proteinGoal,
        'carbGoal': carbGoal,
        'fatGoal': fatGoal,
        'waterGoal': waterGoal,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: json['name'],
        age: json['age'],
        weight: (json['weight'] as num).toDouble(),
        height: (json['height'] as num).toDouble(),
        goal: json['goal'],
        activity: json['activity'],
        diet: json['diet'],
        calorieGoal: json['calorieGoal'],
        proteinGoal: json['proteinGoal'],
        carbGoal: json['carbGoal'],
        fatGoal: json['fatGoal'],
        waterGoal: json['waterGoal'] ?? 8,
      );
}

// ── Meal Plan ──────────────────────────────────────────────────────────
class MealPlan {
  final String id;
  final DateTime createdAt;
  final List<PlanDay> days;
  final List<GroceryItem> groceryList;
  final String? weeklyTip;

  MealPlan({
    required this.id,
    required this.createdAt,
    required this.days,
    required this.groceryList,
    this.weeklyTip,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'days': days.map((d) => d.toJson()).toList(),
        'groceryList': groceryList.map((g) => g.toJson()).toList(),
        'weeklyTip': weeklyTip,
      };

  factory MealPlan.fromJson(Map<String, dynamic> json) => MealPlan(
        id: json['id'],
        createdAt: DateTime.parse(json['createdAt']),
        days: (json['days'] as List).map((d) => PlanDay.fromJson(d)).toList(),
        groceryList:
            (json['groceryList'] as List).map((g) => GroceryItem.fromJson(g)).toList(),
        weeklyTip: json['weeklyTip'],
      );
}

class PlanDay {
  final String day;
  final int totalCalories;
  final List<PlannedMeal> meals;

  PlanDay({required this.day, required this.totalCalories, required this.meals});

  Map<String, dynamic> toJson() => {
        'day': day,
        'totalCalories': totalCalories,
        'meals': meals.map((m) => m.toJson()).toList(),
      };

  factory PlanDay.fromJson(Map<String, dynamic> json) => PlanDay(
        day: json['day'],
        totalCalories: json['totalCalories'],
        meals: (json['meals'] as List).map((m) => PlannedMeal.fromJson(m)).toList(),
      );
}

class PlannedMeal {
  final String type;
  final String name;
  final String description;
  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final String prepTime;
  final String emoji;

  PlannedMeal({
    required this.type,
    required this.name,
    required this.description,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.prepTime,
    required this.emoji,
  });

  Map<String, dynamic> toJson() => {
        'type': type,
        'name': name,
        'description': description,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'prepTime': prepTime,
        'emoji': emoji,
      };

  factory PlannedMeal.fromJson(Map<String, dynamic> json) => PlannedMeal(
        type: json['type'],
        name: json['name'],
        description: json['description'] ?? '',
        calories: json['calories'],
        protein: (json['protein'] as num).toDouble(),
        carbs: (json['carbs'] as num).toDouble(),
        fat: (json['fat'] as num).toDouble(),
        prepTime: json['prepTime'] ?? '15 min',
        emoji: json['emoji'] ?? '🍽️',
      );
}

class GroceryItem {
  final String item;
  final String amount;
  final String category;
  bool checked;

  GroceryItem({
    required this.item,
    required this.amount,
    required this.category,
    this.checked = false,
  });

  Map<String, dynamic> toJson() => {
        'item': item,
        'amount': amount,
        'category': category,
        'checked': checked,
      };

  factory GroceryItem.fromJson(Map<String, dynamic> json) => GroceryItem(
        item: json['item'],
        amount: json['amount'],
        category: json['category'] ?? 'Other',
        checked: json['checked'] ?? false,
      );
}

// ── Scan Result ────────────────────────────────────────────────────────
class ScanResult {
  final String title;
  final List<FoodItem> items;
  final int totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;
  final int healthScore;
  final String? tip;

  ScanResult({
    required this.title,
    required this.items,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
    required this.healthScore,
    this.tip,
  });

  factory ScanResult.fromJson(Map<String, dynamic> json) => ScanResult(
        title: json['title'] ?? 'Food Analysis',
        items: (json['items'] as List?)?.map((i) => FoodItem.fromJson(i)).toList() ?? [],
        totalCalories: json['totalCalories'] ?? 0,
        totalProtein: (json['totalProtein'] as num?)?.toDouble() ?? 0,
        totalCarbs: (json['totalCarbs'] as num?)?.toDouble() ?? 0,
        totalFat: (json['totalFat'] as num?)?.toDouble() ?? 0,
        healthScore: json['healthScore'] ?? 5,
        tip: json['tip'],
      );
}
