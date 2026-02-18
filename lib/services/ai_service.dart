import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/models.dart';

class AIService {
  static const String _baseUrl = 'https://api.anthropic.com/v1/messages';
  static const String _model = 'claude-sonnet-4-6';

  // ── Replace with your actual Anthropic API key ─────────────────────
  // Get yours free at: https://console.anthropic.com
  static const String _apiKey = 'YOUR_ANTHROPIC_API_KEY_HERE';

  static Future<String> _callClaude({
    required List<Map<String, dynamic>> messages,
    String system = '',
    int maxTokens = 1500,
  }) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': _apiKey,
        'anthropic-version': '2023-06-01',
      },
      body: jsonEncode({
        'model': _model,
        'max_tokens': maxTokens,
        'system': system,
        'messages': messages,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('API error: ${response.statusCode} - ${response.body}');
    }

    final data = jsonDecode(response.body);
    final content = data['content'] as List;
    return content.map((b) => b['text'] ?? '').join('');
  }

  static Map<String, dynamic>? _parseJson(String text) {
    try {
      final clean = text
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();
      return jsonDecode(clean);
    } catch (e) {
      return null;
    }
  }

  // ── Scan Food / Menu Image ─────────────────────────────────────────
  static Future<ScanResult> scanFoodImage(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);
    final ext = imageFile.path.split('.').last.toLowerCase();
    final mediaType = ext == 'png' ? 'image/png' : 'image/jpeg';

    const prompt = '''You are a professional nutritionist and food scientist. Analyze this image carefully.

This could be: a restaurant menu, a food label, a plate of food, a meal photo, or any food-related image.

Return ONLY valid JSON in this exact format (no markdown, no explanation):
{
  "title": "What you identified (e.g. Restaurant Menu, Home-cooked meal, Food label)",
  "items": [
    {
      "name": "Food item name",
      "portion": "Estimated portion size",
      "calories": 350,
      "protein": 28,
      "carbs": 35,
      "fat": 10,
      "fiber": 4,
      "notes": "Brief note about this item"
    }
  ],
  "totalCalories": 650,
  "totalProtein": 45,
  "totalCarbs": 70,
  "totalFat": 20,
  "healthScore": 7,
  "tip": "One actionable nutrition tip based on what you see"
}

Be accurate with calories. For menus, list available items (up to 8 key items). For meals, list what you see on the plate. All numbers must be integers.''';

    final messages = [
      {
        'role': 'user',
        'content': [
          {
            'type': 'image',
            'source': {
              'type': 'base64',
              'media_type': mediaType,
              'data': base64Image,
            },
          },
          {'type': 'text', 'text': prompt},
        ],
      },
    ];

    final raw = await _callClaude(messages: messages, maxTokens: 1500);
    final parsed = _parseJson(raw);
    if (parsed == null) {
      throw Exception('Could not analyze image. Please try a clearer photo.');
    }
    return ScanResult.fromJson(parsed);
  }

  // ── Generate Meal Plan ─────────────────────────────────────────────
  static Future<MealPlan> generateMealPlan({
    required UserProfile profile,
    required String diet,
    required String goal,
    required int days,
    required String allergies,
  }) async {
    final prompt = '''You are a professional nutritionist. Create a detailed $days-day meal plan.

User profile:
- Goal: $goal
- Diet preference: $diet
- Daily calorie target: ${profile.calorieGoal} kcal
- Protein target: ${profile.proteinGoal}g
- Carbs target: ${profile.carbGoal}g
- Fat target: ${profile.fatGoal}g
- Allergies/restrictions: ${allergies.isEmpty ? 'none' : allergies}

Return ONLY valid JSON (no markdown, no explanation):
{
  "days": [
    {
      "day": "Day 1",
      "totalCalories": 1950,
      "meals": [
        {
          "type": "Breakfast",
          "name": "Meal name",
          "description": "Brief description with key ingredients",
          "calories": 450,
          "protein": 30,
          "carbs": 45,
          "fat": 15,
          "prepTime": "10 min",
          "emoji": "🥣"
        }
      ]
    }
  ],
  "groceryList": [
    { "item": "Chicken breast", "amount": "500g", "category": "Protein" },
    { "item": "Oats", "amount": "200g", "category": "Grains" }
  ],
  "weeklyTip": "One helpful nutrition tip for this plan"
}

Include breakfast, lunch, dinner, and 1-2 snacks per day. All calorie values must be integers. Categories for grocery: Protein, Vegetables, Fruits, Grains, Dairy, Fats, Other.''';

    final raw = await _callClaude(
      messages: [
        {'role': 'user', 'content': prompt}
      ],
      maxTokens: 4096,
    );

    final parsed = _parseJson(raw);
    if (parsed == null) {
      throw Exception('Failed to generate meal plan. Please try again.');
    }

    return MealPlan(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      days: (parsed['days'] as List).map((d) => PlanDay.fromJson(d)).toList(),
      groceryList: (parsed['groceryList'] as List?)
              ?.map((g) => GroceryItem.fromJson(g))
              .toList() ??
          [],
      weeklyTip: parsed['weeklyTip'],
    );
  }

  // ── Ask AI Nutrition Question ──────────────────────────────────────
  static Future<String> askNutritionQuestion(String question) async {
    const system = '''You are a professional nutritionist and dietitian. 
Answer questions clearly, accurately, and helpfully. Keep answers concise (under 150 words).
Always give practical, actionable advice.''';

    final raw = await _callClaude(
      messages: [
        {'role': 'user', 'content': question}
      ],
      system: system,
      maxTokens: 300,
    );
    return raw;
  }

  // ── Analyze Meal for Tips ──────────────────────────────────────────
  static Future<String> getMealInsight(MealEntry meal, UserProfile profile) async {
    final prompt = '''Analyze this meal for nutrition:
Meal: ${meal.name}
Calories: ${meal.calories} kcal
Protein: ${meal.protein}g, Carbs: ${meal.carbs}g, Fat: ${meal.fat}g

User's daily goal: ${profile.calorieGoal} kcal, Protein: ${profile.proteinGoal}g
User goal: ${profile.goal}

Give ONE specific, practical tip in 2 sentences max.''';

    return _callClaude(
      messages: [
        {'role': 'user', 'content': prompt}
      ],
      maxTokens: 150,
    );
  }
}
