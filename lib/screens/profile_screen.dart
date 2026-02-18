import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../models/models.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _editing = false;

  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  String _goal = 'maintain';
  String _activity = 'moderate';
  String _diet = 'balanced';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final p = context.read<AppState>().profile;
    _nameCtrl.text = p.name;
    _ageCtrl.text = p.age.toString();
    _weightCtrl.text = p.weight.toString();
    _heightCtrl.text = p.height.toString();
    _goal = p.goal;
    _activity = p.activity;
    _diet = p.diet;
  }

  void _save() {
    final profile = UserProfile.calculate(
      name: _nameCtrl.text.isEmpty ? 'You' : _nameCtrl.text,
      age: int.tryParse(_ageCtrl.text) ?? 30,
      weight: double.tryParse(_weightCtrl.text) ?? 70,
      height: double.tryParse(_heightCtrl.text) ?? 175,
      goal: _goal,
      activity: _activity,
      diet: _diet,
    );
    context.read<AppState>().setProfile(profile);
    setState(() => _editing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Profile saved! Goals recalculated.',
            style: GoogleFonts.syne(fontWeight: FontWeight.w600)),
        backgroundColor: AppTheme.accentDim,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final p = state.profile;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Profile',
                      style: GoogleFonts.syne(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary)),
                  TextButton(
                    onPressed: () =>
                        setState(() => _editing = !_editing),
                    child: Text(
                      _editing ? 'Cancel' : 'Edit',
                      style: TextStyle(color: AppTheme.accent),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              if (!_editing) _buildView(p, state) else _buildForm(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildView(UserProfile p, AppState state) {
    return Column(
      children: [
        // Profile card
        AppCard(
          accent: true,
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppTheme.accentGlow,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: AppTheme.accent, width: 2),
                    ),
                    child: const Center(
                        child: Text('🧑',
                            style: TextStyle(fontSize: 30))),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name,
                          style: GoogleFonts.syne(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textPrimary)),
                      Text(
                        '${p.goal} · ${p.activity} · ${p.diet}',
                        style: TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(color: AppTheme.border),
              _statRow('Age', '${p.age} years'),
              _statRow('Weight', '${p.weight} kg'),
              _statRow('Height', '${p.height} cm'),
            ],
          ),
        ),

        // Daily goals
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle('DAILY NUTRITION GOALS'),
              _goalRow('🔥 Calories',
                  '${p.calorieGoal} kcal', AppTheme.accent),
              _goalRow(
                  '💪 Protein', '${p.proteinGoal}g', AppTheme.proteinColor),
              _goalRow('🌾 Carbs', '${p.carbGoal}g', AppTheme.carbColor),
              _goalRow('🥑 Fat', '${p.fatGoal}g', AppTheme.fatColor),
              _goalRow('💧 Water', '${p.waterGoal} cups', AppTheme.blue),
            ],
          ),
        ),

        // Today's summary
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle("TODAY'S SUMMARY"),
              _statRow('Calories consumed',
                  '${state.consumedCalories} kcal'),
              _statRow('Meals logged', '${state.todayMeals.length}'),
              _statRow(
                  'Water intake', '${state.waterCups * 250}ml'),
              _statRow(
                'Calorie status',
                state.remainingCalories >= 0
                    ? '${state.remainingCalories} kcal remaining'
                    : '${-state.remainingCalories} kcal over',
              ),
            ],
          ),
        ),

        ElevatedButton(
          onPressed: () => setState(() => _editing = true),
          child: const Text('✏️ Edit Profile & Recalculate Goals'),
        ),
      ],
    );
  }

  Widget _statRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  color: AppTheme.textMuted, fontSize: 13)),
          Text(value,
              style: GoogleFonts.jetBrainsMono(
                  fontSize: 13,
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _goalRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  color: AppTheme.textMuted, fontSize: 13)),
          Text(value,
              style: GoogleFonts.jetBrainsMono(
                  fontSize: 14,
                  color: color,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle('PERSONAL INFO'),
              _field('Your Name', _nameCtrl, hint: 'e.g. Alex'),
              _field('Age', _ageCtrl, hint: 'e.g. 28', type: TextInputType.number),
              _field('Weight (kg)', _weightCtrl, hint: 'e.g. 70', type: TextInputType.number),
              _field('Height (cm)', _heightCtrl, hint: 'e.g. 175', type: TextInputType.number),
            ],
          ),
        ),

        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle('GOAL'),
              ChipSelector(
                options: const ['lose', 'maintain', 'gain'],
                labels: const ['🔥 Lose Weight', '⚖️ Maintain', '💪 Gain Muscle'],
                selected: _goal,
                onSelect: (v) => setState(() => _goal = v),
              ),
            ],
          ),
        ),

        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle('ACTIVITY LEVEL'),
              ChipSelector(
                options: const ['sedentary', 'light', 'moderate', 'active'],
                labels: const ['Sedentary', 'Light', 'Moderate', 'Active'],
                selected: _activity,
                onSelect: (v) => setState(() => _activity = v),
              ),
            ],
          ),
        ),

        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle('DIET PREFERENCE'),
              ChipSelector(
                options: const ['balanced', 'high-protein', 'low-carb', 'vegetarian', 'vegan', 'keto'],
                selected: _diet,
                onSelect: (v) => setState(() => _diet = v),
              ),
            ],
          ),
        ),

        ElevatedButton(
          onPressed: _save,
          child: const Text('Save & Calculate My Goals'),
        ),
      ],
    );
  }

  Widget _field(String label, TextEditingController ctrl,
      {String? hint, TextInputType? type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: GoogleFonts.jetBrainsMono(
                  fontSize: 11,
                  color: AppTheme.textMuted,
                  letterSpacing: 0.5)),
          const SizedBox(height: 6),
          TextField(
            controller: ctrl,
            keyboardType: type,
            style: const TextStyle(
                color: AppTheme.textPrimary, fontSize: 14),
            decoration:
                InputDecoration(hintText: hint),
          ),
        ],
      ),
    );
  }
}
