import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../models/models.dart';
import 'package:intl/intl.dart';

class MealDetailScreen extends StatelessWidget {
  final MealEntry meal;
  const MealDetailScreen({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.bg,
        title: Text(meal.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppTheme.red),
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: AppTheme.card,
                  title: Text('Remove Meal',
                      style: GoogleFonts.syne(color: AppTheme.textPrimary)),
                  content: Text(
                      'Remove "${meal.name}" from today\'s log?',
                      style: TextStyle(color: AppTheme.textMuted)),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancel')),
                    TextButton(
                      onPressed: () {
                        context.read<AppState>().removeMeal(meal.id);
                        Navigator.pop(ctx);
                        Navigator.pop(context);
                      },
                      child: const Text('Remove',
                          style: TextStyle(color: AppTheme.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppTheme.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Center(
                        child: Text(meal.emoji,
                            style: const TextStyle(fontSize: 32))),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(meal.name,
                            style: GoogleFonts.syne(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary)),
                        const SizedBox(height: 4),
                        Text(
                          '${meal.type.toUpperCase()} · ${DateFormat('h:mm a').format(meal.loggedAt)}',
                          style: GoogleFonts.jetBrainsMono(
                              fontSize: 11, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Big calorie
              AppCard(
                accent: true,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _bigNum('${meal.calories}', 'kcal', AppTheme.accent),
                        _divider(),
                        _bigNum('${meal.protein.round()}g', 'protein',
                            AppTheme.proteinColor),
                        _divider(),
                        _bigNum('${meal.carbs.round()}g', 'carbs',
                            AppTheme.carbColor),
                        _divider(),
                        _bigNum('${meal.fat.round()}g', 'fat',
                            AppTheme.fatColor),
                      ],
                    ),
                    if (meal.healthScore != null) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text(
                            'Health Score: ',
                            style: TextStyle(
                                color: AppTheme.textMuted, fontSize: 12),
                          ),
                          ...List.generate(10, (i) {
                            return Text(
                              i < meal.healthScore! ? '⭐' : '☆',
                              style: const TextStyle(fontSize: 14),
                            );
                          }),
                          Text(
                            ' ${meal.healthScore}/10',
                            style: GoogleFonts.jetBrainsMono(
                                fontSize: 12, color: AppTheme.accent),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              // Food items breakdown
              if (meal.items.isNotEmpty) ...[
                SectionTitle('FOOD BREAKDOWN'),
                AppCard(
                  child: Column(
                    children: [
                      ...meal.items.map((item) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(item.name,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                              color: AppTheme.textPrimary)),
                                      const SizedBox(height: 2),
                                      Text(item.portion,
                                          style: TextStyle(
                                              color: AppTheme.textMuted,
                                              fontSize: 11)),
                                      const SizedBox(height: 4),
                                      NutrientRow(
                                          protein: item.protein,
                                          carbs: item.carbs,
                                          fat: item.fat),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${item.calories} kcal',
                                  style: GoogleFonts.jetBrainsMono(
                                      fontSize: 12,
                                      color: AppTheme.accent,
                                      fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ),
                ),
              ],

              // AI Tip
              if (meal.aiTip != null) ...[
                AppCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('💡 ', style: TextStyle(fontSize: 18)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('AI Nutrition Tip',
                                style: GoogleFonts.syne(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.accent)),
                            const SizedBox(height: 6),
                            Text(meal.aiTip!,
                                style: TextStyle(
                                    color: AppTheme.textMuted,
                                    fontSize: 13,
                                    height: 1.5)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _bigNum(String val, String label, Color color) {
    return Column(
      children: [
        Text(val,
            style: GoogleFonts.syne(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: color)),
        Text(label,
            style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
      ],
    );
  }

  Widget _divider() {
    return Container(width: 1, height: 36, color: AppTheme.border);
  }
}
