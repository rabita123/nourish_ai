import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/ai_service.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../models/models.dart';

class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  String _diet       = 'balanced';
  String _goal       = 'maintain';
  int    _days       = 3;
  String _allergies  = '';
  bool   _loading    = false;
  String _error      = '';
  final  _allergyController = TextEditingController();

  Future<void> _generate() async {
    setState(() { _loading = true; _error = ''; });
    try {
      final state = context.read<AppState>();
      final plan  = await AIService.generateMealPlan(
        profile:   state.profile,
        diet:      _diet,
        goal:      _goal,
        days:      _days,
        allergies: _allergies,
      );
      state.setMealPlan(plan);
      setState(() {});
    } catch (e) {
      setState(() => _error = e.toString().replaceAll('Exception: ', ''));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      backgroundColor: AppTheme.bg,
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
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.accentSecondary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppTheme.accentSecondary.withOpacity(0.2)),
                    ),
                    child: const Icon(Icons.calendar_month_rounded,
                        color: AppTheme.accentSecondary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Meal Planner',
                        style: GoogleFonts.syne(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        'AI-personalized nutrition plans',
                        style: GoogleFonts.inter(
                            color: AppTheme.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Generation form ──────────────────────────────────
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTitle('Dietary Preference'),
                    ChipSelector(
                      options: const [
                        'balanced', 'high-protein', 'low-carb',
                        'vegetarian', 'vegan', 'keto'
                      ],
                      selected: _diet,
                      onSelect: (v) => setState(() => _diet = v),
                    ),
                    const SizedBox(height: 20),

                    SectionTitle('Your Goal'),
                    ChipSelector(
                      options: const [
                        'lose weight', 'maintain',
                        'gain muscle', 'energy boost'
                      ],
                      selected: _goal,
                      onSelect: (v) => setState(() => _goal = v),
                    ),
                    const SizedBox(height: 20),

                    SectionTitle('Days to Plan'),
                    ChipSelector(
                      options: const ['1', '3', '5', '7'],
                      labels: const ['1 day', '3 days', '5 days', '7 days'],
                      selected: '$_days',
                      onSelect: (v) => setState(() => _days = int.parse(v)),
                    ),
                    const SizedBox(height: 20),

                    SectionTitle('Allergies / Foods to Avoid'),
                    TextField(
                      controller: _allergyController,
                      style: GoogleFonts.inter(
                          color: AppTheme.textPrimary, fontSize: 14),
                      onChanged: (v) => _allergies = v,
                      decoration: InputDecoration(
                        hintText: 'e.g. nuts, dairy, gluten…',
                        prefixIcon: Icon(Icons.block_rounded,
                            color: AppTheme.textMuted, size: 18),
                      ),
                    ),
                    const SizedBox(height: 20),

                    if (_error.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.red.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: AppTheme.red.withOpacity(0.25)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.warning_rounded,
                                color: AppTheme.red, size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(_error,
                                  style: GoogleFonts.inter(
                                      color: AppTheme.red, fontSize: 13)),
                            ),
                          ],
                        ),
                      ),

                    ElevatedButton.icon(
                      onPressed: _loading ? null : _generate,
                      icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                      label: Text(_loading
                          ? 'Generating…'
                          : 'Generate Meal Plan'),
                    ),
                  ],
                ),
              ),

              if (_loading) ...[
                const SizedBox(height: 32),
                const LoadingView(
                    message:
                        'Creating your personalized meal plan…\nThis takes 10–15 seconds.'),
                const SizedBox(height: 32),
              ],

              // ── Plan result ──────────────────────────────────────
              if (state.currentPlan != null && !_loading) ...[
                if (state.currentPlan!.weeklyTip != null)
                  _TipCard(tip: state.currentPlan!.weeklyTip!),

                ...state.currentPlan!.days.map((day) => _DayCard(day: day)),

                if (state.currentPlan!.groceryList.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.shopping_bag_rounded, size: 16),
                    label: Text(
                        'View Grocery List (${state.currentPlan!.groceryList.length} items)'),
                  ),
                ],

                const SizedBox(height: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final String tip;
  const _TipCard({required this.tip});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.accentSecondary.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: AppTheme.accentSecondary.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_rounded,
              color: AppTheme.accentSecondary, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              tip,
              style: GoogleFonts.inter(
                  color: AppTheme.accentSecondary,
                  fontSize: 13,
                  height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayCard extends StatefulWidget {
  final PlanDay day;
  const _DayCard({required this.day});

  @override
  State<_DayCard> createState() => _DayCardState();
}

class _DayCardState extends State<_DayCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.day.day,
                  style: GoogleFonts.syne(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.2,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.accentGlow,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${widget.day.totalCalories} kcal',
                        style: GoogleFonts.jetBrainsMono(
                            fontSize: 11, color: AppTheme.accent),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      _expanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: AppTheme.textMuted,
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_expanded) ...[
            const SizedBox(height: 14),
            ...widget.day.meals.map((meal) => _MealCard(meal: meal)),
          ],
        ],
      ),
    );
  }
}

class _MealCard extends StatelessWidget {
  final PlannedMeal meal;
  const _MealCard({required this.meal});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(meal.emoji,
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 6),
                  Text(
                    meal.type.toUpperCase(),
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 10,
                      color: AppTheme.textMuted,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${meal.calories} kcal',
                      style: GoogleFonts.jetBrainsMono(
                          fontSize: 10, color: AppTheme.accent),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    children: [
                      const Icon(Icons.schedule_rounded,
                          size: 12, color: AppTheme.textMuted),
                      const SizedBox(width: 3),
                      Text(
                        meal.prepTime,
                        style: GoogleFonts.inter(
                            fontSize: 10, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            meal.name,
            style: GoogleFonts.syne(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
              letterSpacing: -0.2,
            ),
          ),
          if (meal.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              meal.description,
              style: GoogleFonts.inter(
                  color: AppTheme.textMuted, fontSize: 12, height: 1.5),
            ),
          ],
          const SizedBox(height: 10),
          NutrientRow(
              protein: meal.protein, carbs: meal.carbs, fat: meal.fat),
        ],
      ),
    );
  }
}
