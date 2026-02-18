import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../models/models.dart';

class GroceryScreen extends StatelessWidget {
  const GroceryScreen({super.key});

  static const _categories = [
    'Protein', 'Vegetables', 'Fruits', 'Grains', 'Dairy', 'Fats', 'Other'
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final items = state.currentPlan?.groceryList ?? [];

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: items.isEmpty
            ? EmptyState(
                emoji: '🛒',
                title: 'No Grocery List Yet',
                subtitle:
                    'Generate a meal plan first and your personalized grocery list will appear here automatically.',
                buttonLabel: 'Generate Meal Plan',
                onButton: () {},
              )
            : CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Grocery List',
                            style: GoogleFonts.syne(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${items.where((i) => i.checked).length}/${items.length} items checked',
                                style: GoogleFonts.jetBrainsMono(
                                    fontSize: 12,
                                    color: AppTheme.textMuted),
                              ),
                              GestureDetector(
                                onTap: () {
                                  for (var i = 0;
                                      i < items.length;
                                      i++) {
                                    if (items[i].checked) {
                                      state.toggleGroceryItem(i);
                                    }
                                  }
                                },
                                child: Text(
                                  'Reset',
                                  style: TextStyle(
                                      color: AppTheme.accent,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          // Progress bar
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: items.isEmpty
                                  ? 0
                                  : items.where((i) => i.checked).length /
                                      items.length,
                              backgroundColor: AppTheme.surface,
                              valueColor: const AlwaysStoppedAnimation(
                                  AppTheme.accent),
                              minHeight: 6,
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),

                  ..._categories.map((cat) {
                    final catItems = items
                        .asMap()
                        .entries
                        .where((e) =>
                            (e.value.category) == cat ||
                            (cat == 'Other' &&
                                !_categories
                                    .sublist(0, _categories.length - 1)
                                    .contains(e.value.category)))
                        .toList();

                    if (catItems.isEmpty) {
                      return const SliverToBoxAdapter(child: SizedBox());
                    }

                    return SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                        child: AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SectionTitle(_catEmoji(cat) + ' ' + cat),
                              ...catItems.map(
                                (e) => _GroceryTile(
                                  item: e.value,
                                  onTap: () =>
                                      state.toggleGroceryItem(e.key),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                  const SliverToBoxAdapter(child: SizedBox(height: 80)),
                ],
              ),
      ),
    );
  }

  String _catEmoji(String cat) {
    switch (cat) {
      case 'Protein': return '🥩';
      case 'Vegetables': return '🥦';
      case 'Fruits': return '🍎';
      case 'Grains': return '🌾';
      case 'Dairy': return '🥛';
      case 'Fats': return '🥑';
      default: return '🛒';
    }
  }
}

class _GroceryTile extends StatelessWidget {
  final GroceryItem item;
  final VoidCallback onTap;
  const _GroceryTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color:
                    item.checked ? AppTheme.accent : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: item.checked
                      ? AppTheme.accent
                      : AppTheme.border,
                  width: 2,
                ),
              ),
              child: item.checked
                  ? const Icon(Icons.check,
                      size: 14, color: AppTheme.bg)
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                item.item,
                style: TextStyle(
                  fontSize: 14,
                  color: item.checked
                      ? AppTheme.textMuted
                      : AppTheme.textPrimary,
                  decoration: item.checked
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
            ),
            Text(
              item.amount,
              style: GoogleFonts.jetBrainsMono(
                  fontSize: 11, color: AppTheme.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
