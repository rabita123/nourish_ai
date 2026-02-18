import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../services/ai_service.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../models/models.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  File? _imageFile;
  ScanResult? _result;
  bool _loading = false;
  String _error = '';
  final _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked != null) {
        setState(() {
          _imageFile = File(picked.path);
          _result = null;
          _error = '';
        });
      }
    } catch (e) {
      setState(() => _error = 'Could not access camera/gallery: $e');
    }
  }

  Future<void> _analyze() async {
    if (_imageFile == null) return;
    setState(() {
      _loading = true;
      _error = '';
      _result = null;
    });
    try {
      final result = await AIService.scanFoodImage(_imageFile!);
      setState(() => _result = result);
    } catch (e) {
      setState(() => _error = e.toString().replaceAll('Exception: ', ''));
    } finally {
      setState(() => _loading = false);
    }
  }

  void _addToLog() {
    if (_result == null) return;
    final state = context.read<AppState>();
    final meal  = state.createMealFromScan(_result!);
    state.addMeal(meal);
    _reset();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${_result!.title} added to today\'s log',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppTheme.accentDim,
      ),
    );
  }

  void _reset() => setState(() {
        _imageFile = null;
        _result    = null;
        _error     = '';
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppTheme.accent.withOpacity(0.2)),
                    ),
                    child: const Icon(Icons.document_scanner_rounded,
                        color: AppTheme.accent, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Food Scanner',
                        style: GoogleFonts.syne(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        'AI-powered calorie analysis',
                        style: GoogleFonts.inter(
                            color: AppTheme.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              if (_imageFile == null)
                _buildPickerArea()
              else
                _buildImagePreview(),

              if (_error.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.red.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppTheme.red.withOpacity(0.25)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_rounded,
                          color: AppTheme.red, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(_error,
                            style: GoogleFonts.inter(
                                color: AppTheme.red, fontSize: 13)),
                      ),
                    ],
                  ),
                ),
              ],

              if (_loading) ...[
                const SizedBox(height: 40),
                const LoadingView(
                    message:
                        'AI is analyzing your food…\nThis takes a few seconds.'),
              ],

              if (_result != null) ...[
                const SizedBox(height: 20),
                _buildResult(_result!),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPickerArea() {
    return Column(
      children: [
        GestureDetector(
          onTap: () => _pickImage(ImageSource.camera),
          child: Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.accentDim, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.accent.withOpacity(0.06),
                  blurRadius: 24,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppTheme.accent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: AppTheme.accent.withOpacity(0.2)),
                  ),
                  child: const Icon(Icons.camera_alt_rounded,
                      color: AppTheme.accent, size: 30),
                ),
                const SizedBox(height: 14),
                Text(
                  'Take a Photo',
                  style: GoogleFonts.syne(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Point at food, menu, or food label',
                  style: GoogleFonts.inter(
                      color: AppTheme.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => _pickImage(ImageSource.gallery),
          icon: const Icon(Icons.photo_library_rounded, size: 18),
          label: const Text('Choose from Gallery'),
          style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50)),
        ),
        const SizedBox(height: 20),
        AppCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle('Scan Tips'),
              _tip(Icons.restaurant_menu_rounded,
                  'Restaurant menus — AI reads all items & prices'),
              _tip(Icons.dinner_dining_rounded,
                  'Plate of food — AI estimates portions & calories'),
              _tip(Icons.label_rounded,
                  'Food labels — AI extracts exact nutrition facts'),
              _tip(Icons.takeout_dining_rounded,
                  'Takeout containers — AI identifies the dish'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tip(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: GoogleFonts.inter(
                    color: AppTheme.textMuted,
                    fontSize: 13,
                    height: 1.4)),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.file(_imageFile!,
              width: double.infinity, height: 240, fit: BoxFit.cover),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _reset,
                icon: const Icon(Icons.close_rounded, size: 16),
                label: const Text('Clear'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _analyze,
                icon: const Icon(Icons.search_rounded, size: 18),
                label:
                    Text(_loading ? 'Analyzing…' : 'Analyze Calories'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildResult(ScanResult result) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.accentDim, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: AppTheme.accent.withOpacity(0.08),
                blurRadius: 24,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      result.title,
                      style: GoogleFonts.syne(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppTheme.accentGlow,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: AppTheme.accent.withOpacity(0.2)),
                    ),
                    child: Text(
                      'Score ${result.healthScore}/10',
                      style: GoogleFonts.jetBrainsMono(
                          fontSize: 11, color: AppTheme.accent),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(color: AppTheme.border, height: 1),
              const SizedBox(height: 14),
              ...result.items.map((item) => _buildFoodItem(item)),
              const Divider(color: AppTheme.accentDim, height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'TOTAL',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 11,
                      color: AppTheme.textMuted,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text(
                    '${result.totalCalories} kcal',
                    style: GoogleFonts.syne(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                      child: _macroBox('Protein',
                          '${result.totalProtein.round()}g',
                          AppTheme.proteinColor)),
                  const SizedBox(width: 8),
                  Expanded(
                      child: _macroBox('Carbs',
                          '${result.totalCarbs.round()}g',
                          AppTheme.carbColor)),
                  const SizedBox(width: 8),
                  Expanded(
                      child: _macroBox(
                          'Fat',
                          '${result.totalFat.round()}g',
                          AppTheme.fatColor)),
                ],
              ),
              if (result.tip != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.accentGlow,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: AppTheme.accent.withOpacity(0.15)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.lightbulb_rounded,
                          color: AppTheme.accent, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          result.tip!,
                          style: GoogleFonts.inter(
                              color: AppTheme.accent,
                              fontSize: 12,
                              height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _addToLog,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Add to Today\'s Log'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _reset,
          icon: const Icon(Icons.camera_alt_rounded, size: 16),
          label: const Text('Scan Another Food'),
        ),
      ],
    );
  }

  Widget _buildFoodItem(FoodItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 3),
                Text(
                  '${item.portion} · P ${item.protein.round()}g  C ${item.carbs.round()}g  F ${item.fat.round()}g',
                  style: GoogleFonts.jetBrainsMono(
                      fontSize: 10, color: AppTheme.textMuted),
                ),
                if (item.notes != null && item.notes!.isNotEmpty)
                  Text(item.notes!,
                      style: GoogleFonts.inter(
                          fontSize: 11,
                          color: AppTheme.textMuted,
                          height: 1.4)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${item.calories}',
                  style: GoogleFonts.syne(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.accent,
                  ),
                ),
                TextSpan(
                  text: ' kcal',
                  style: GoogleFonts.inter(
                      fontSize: 11, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _macroBox(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.syne(
                fontSize: 17, fontWeight: FontWeight.w800, color: color),
          ),
          const SizedBox(height: 2),
          Text(label,
              style: GoogleFonts.inter(
                  fontSize: 10, color: AppTheme.textMuted)),
        ],
      ),
    );
  }
}
