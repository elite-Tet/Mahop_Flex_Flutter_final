import 'package:flutter_test/flutter_test.dart';
import 'package:mahopflex/data/dummy/dummy_ingredient.dart';
import 'package:mahopflex/data/dummy/dummy_recipe.dart';
import 'package:mahopflex/logic/pantry_store.dart';

void main() {
  group('formatQty', () {
    test('counted items show whole numbers and halves', () {
      expect(formatQty(eggs, 2), '2');
      expect(formatQty(eggs, 1.5), '1½');
      expect(formatQty(eggs, 0.5), '½');
      expect(formatQty(bread, 4), '4 slices');
    });

    test('grams and ml round to tidy numbers', () {
      expect(formatQty(butter, 23), '25 g');
      expect(formatQty(milk, 150), '150 ml');
      expect(formatQty(chicken, 333.3), '330 g');
    });
  });

  group('pantry steps', () {
    test('step size follows the unit', () {
      expect(eggs.pantryStep, 1);
      expect(milk.pantryStep, 50);
      expect(butter.pantryStep, 10);
      expect(chicken.pantryStep, 50);
    });
  });

  group('matching', () {
    final omelette = dummyRecipes.firstWhere((r) => r.id == 'r1');

    test('amount matters, not just presence', () {
      final m = RecipeMatch(omelette, [
        IngredientCheck(eggs, 2, 6),
        IngredientCheck(milk, 100, 1), // 1 ml is not enough
        IngredientCheck(butter, 20, 200),
      ]);
      expect(m.isReady, isFalse);
      expect(m.missing.single.ingredient.name, 'Milk');
      expect(m.missing.single.shortBy, 99);
    });

    test('match percentage uses ingredient ids', () {
      expect(omelette.getMatchPercentage({eggs.id, milk.id, butter.id}), 100);
      expect(omelette.getMatchPercentage({'Eggs', 'milk'}), 0);
    });

    test('every recipe has cook-mode steps', () {
      for (final r in dummyRecipes) {
        expect(r.steps, isNotEmpty, reason: r.title);
      }
    });
  });
}
