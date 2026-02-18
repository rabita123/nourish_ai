import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../models/models.dart';
import 'meal_detail_screen.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Header ──────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Good ${_greeting()}',
                          style: GoogleFonts.inter(
                            color: AppTheme.textMuted,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          state.profile.name,
                          style: GoogleFonts.syne(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.yellow.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppTheme.yellow.withOpacity(0.25)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.local_fire_department_rounded,
                              size: 16, color: AppTheme.yellow),
                          const SizedBox(width: 6),
                          Text(
                            '${state.streak} day',
                            style: GoogleFonts.syne(
                              fontSize: 12,
                              color: AppTheme.yellow,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Calorie Card ─────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: _CalorieCard(state: state),
              ),
            ),

            // ── Water Tracker ────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                child: _WaterCard(state: state),
              ),
            ),

            // ── Meals Header ─────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: SectionTitle(
                  'Meals Today',
                  trailing: Text(
                    '${state.todayMeals.length} logged',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppTheme.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),

            // ── Meal List ────────────────────────────────────────────
            state.todayMeals.isEmpty
                ? SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      child: EmptyState(
                        emoji: '🍽️',
                        title: 'No meals logged yet',
                        subtitle:
                            'Use the Scan tab to analyze any food or menu and log your meals.',
                      ),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) {
                        final meal = state.todayMeals[i];
                        return Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 20),
                          child: _MealTile(
                            meal: meal,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      MealDetailScreen(meal: meal)),
                            ),
                          ),
                        );
                      },
                      childCount: state.todayMeals.length,
                    ),
                  ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'morning ☀️';
    if (h < 17) return 'afternoon 🌤';
    return 'evening 🌙';
  }
}

// ── Calorie Summary Card ───────────────────────────────────────────────
class _CalorieCard extends StatelessWidget {
  final AppState state;
  const _CalorieCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final over      = state.consumedCalories > state.profile.calorieGoal;
    final remaining = (state.profile.calorieGoal - state.consumedCalories).abs();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.accentDim, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppTheme.accent.withOpacity(0.1),
            blurRadius: 32,
            spreadRadius: 0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CALORIES TODAY',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 10,
                          color: AppTheme.textMuted,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${state.consumedCalories}',
                        style: GoogleFonts.syne(
                          fontSize: 56,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.accent,
                          height: 1,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'of ${state.profile.calorieGoal} kcal goal',
                        style: GoogleFonts.inter(
                          color: AppTheme.textMuted, fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: over
                        ? AppTheme.red.withOpacity(0.1)
                        : AppTheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: over
                          ? AppTheme.red.withOpacity(0.3)
                          : AppTheme.border,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '$remaining',
                        style: GoogleFonts.syne(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: over ? AppTheme.red : AppTheme.textPrimary,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        over ? 'over' : 'left',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: over ? AppTheme.red : AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: state.caloriePercent,
                backgroundColor: AppTheme.surface,
                valueColor: AlwaysStoppedAnimation(
                    over ? AppTheme.red : AppTheme.accent),
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _MacroBox(
                    label: 'Protein',
                    value: '${state.consumedProtein.round()}g',
                    goal: '${state.profile.proteinGoal}g',
                    percent: state.proteinPercent,
                    color: AppTheme.proteinColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MacroBox(
                    label: 'Carbs',
                    value: '${state.consumedCarbs.round()}g',
                    goal: '${state.profile.carbGoal}g',
                    percent: state.carbPercent,
                    color: AppTheme.carbColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MacroBox(
                    label: 'Fat',
                    value: '${state.consumedFat.round()}g',
                    goal: '${state.profile.fatGoal}g',
                    percent: state.fatPercent,
                    color: AppTheme.fatColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MacroBox extends StatelessWidget {
  final String label, value, goal;
  final double percent;
  final Color color;

  const _MacroBox({
    required this.label,
    required this.value,
    required this.goal,
    required this.percent,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: GoogleFonts.syne(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: percent,
              backgroundColor: AppTheme.bg,
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 3,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '/ $goal',
            style: GoogleFonts.jetBrainsMono(
                fontSize: 9, color: AppTheme.textDim),
          ),
        ],
      ),
    );
  }
}

// ── Water Card ─────────────────────────────────────────────────────────
class _WaterCard extends StatelessWidget {
  final AppState state;
  const _WaterCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final pct = state.profile.waterGoal > 0
        ? state.waterCups / state.profile.waterGoal
        : 0.0;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppTheme.carbColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.water_drop_rounded,
                        size: 18, color: AppTheme.carbColor),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Hydration',
                    style: GoogleFonts.syne(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              Text(
                '${state.waterCups}/${state.profile.waterGoal} cups',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 11,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: List.generate(state.profile.waterGoal, (i) {
              final filled = i < state.waterCups;
              return GestureDetector(
                onTap: () =>
                    state.setWater(i < state.waterCups ? i : i + 1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 6),
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: filled
                        ? AppTheme.carbColor.withOpacity(0.15)
                        : AppTheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: filled
                          ? AppTheme.carbColor.withOpacity(0.4)
                          : AppTheme.border,
                    ),
                  ),
                  child: Icon(
                    Icons.water_drop_rounded,
                    size: 16,
                    color:
                        filled ? AppTheme.carbColor : AppTheme.textDim,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: pct.clamp(0.0, 1.0),
              backgroundColor: AppTheme.surface,
              valueColor:
                  const AlwaysStoppedAnimation(AppTheme.carbColor),
              minHeight: 4,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Meal Tile ──────────────────────────────────────────────────────────
class _MealTile extends StatelessWidget {
  final MealEntry meal;
  final VoidCallback onTap;
  const _MealTile({required this.meal, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.border),
              ),
              child: Center(
                child: Text(meal.emoji,
                    style: const TextStyle(fontSize: 24)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.name,
                    style: GoogleFonts.syne(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: AppTheme.textPrimary,
                      letterSpacing: -0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  NutrientRow(
                    protein: meal.protein,
                    carbs: meal.carbs,
                    fat: meal.fat,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${meal.calories}',
                  style: GoogleFonts.syne(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.accent,
                    height: 1,
                  ),
                ),
                Text(
                  'kcal',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded,
                color: AppTheme.textMuted, size: 18),
          ],
        ),
      ),
    );
  }
}
