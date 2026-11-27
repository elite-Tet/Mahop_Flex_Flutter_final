import 'package:flutter/material.dart';

import '../../data/dummy/dummy_ingredient.dart';
import '../../logic/pantry_store.dart';
import '../../models/ingredient.dart';
import '../../theme/app_theme.dart';
import '../widgets/board.dart';

/// Pantry tab. Each tap moves by a real-world step (1 egg, 50 ml, 10 g),
/// and the banner shows how many recipes are fully covered right now.
class PantryPage extends StatelessWidget {
  const PantryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = PantryStore.instance;
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          if (!store.loaded) return const Center(child: CircularProgressIndicator());

          final inStock = allIngredients.where((i) => store.quantityOf(i) > 0).length;
          final ready = store.readyCount;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Text('Pantry', style: AppText.display(36)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                decoration: BoxDecoration(
                  color: AppColors.signal,
                  borderRadius: BorderRadius.circular(AppRadius.board),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Your pantry covers\neverything for',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, height: 1.3),
                      ),
                    ),
                    Text('$ready', style: AppText.display(44, color: Colors.white)),
                    const SizedBox(width: 6),
                    Text(ready == 1 ? 'recipe' : 'recipes', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              // One list in a fixed order, so a row never jumps away from your finger.
              SectionLabel('Ingredients', trailing: '$inStock of ${allIngredients.length} in stock'),
              const SizedBox(height: 8),
              BoardPanel(child: Column(children: [for (final i in allIngredients) _PantryRow(i)])),
            ],
          );
        },
      ),
    );
  }
}

class _PantryRow extends StatelessWidget {
  final Ingredient ingredient;

  const _PantryRow(this.ingredient);

  @override
  Widget build(BuildContext context) {
    final store = PantryStore.instance;
    final q = store.quantityOf(ingredient);
    final has = q > 0;
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Row(
        children: [
          Opacity(opacity: has ? 1 : 0.55, child: IngredientThumb(ingredient)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ingredient.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                Text(
                  '${formatQty(ingredient, ingredient.pantryStep)} per tap',
                  style: const TextStyle(color: AppColors.dim, fontSize: 11.5),
                ),
              ],
            ),
          ),
          QtyStepper(
            value: has ? formatQty(ingredient, q) : '0',
            onMinus: has ? () => store.decrement(ingredient) : null,
            onPlus: () => store.increment(ingredient),
            minusLabel: 'Less ${ingredient.name}',
            plusLabel: 'More ${ingredient.name}',
          ),
        ],
      ),
    );
  }
}
