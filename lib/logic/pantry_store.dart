import 'package:flutter/foundation.dart';

import '../data/database/database_helper.dart';
import '../data/dummy/dummy_ingredient.dart';
import '../data/dummy/dummy_recipe.dart';
import '../models/ingredient.dart';
import '../models/recipe.dart';
import '../models/user_pantry_item.dart';
import '../services/auth_service.dart';

/// One ingredient line of a recipe, checked against the pantry.
class IngredientCheck {
  final Ingredient ingredient;
  final double needed;
  final double have;

  const IngredientCheck(this.ingredient, this.needed, this.have);

  bool get isEnough => have >= needed;
  double get shortBy => isEnough ? 0 : needed - have;
}

/// How well the pantry covers a recipe at a given number of servings.
class RecipeMatch {
  final Recipe recipe;
  final List<IngredientCheck> checks;

  const RecipeMatch(this.recipe, this.checks);

  int get total => checks.length;
  int get haveCount => checks.where((c) => c.isEnough).length;
  List<IngredientCheck> get missing => checks.where((c) => !c.isEnough).toList();
  bool get isReady => missing.isEmpty;
  double get ratio => total == 0 ? 0 : haveCount / total;
}

/// The signed-in user's pantry, shared by every tab so they update together.
/// Amounts are keyed by ingredient id and saved to SQLite on every change.
class PantryStore extends ChangeNotifier {
  PantryStore._();
  static final PantryStore instance = PantryStore._();

  final Map<String, double> _qty = {};
  String? _userId;
  bool loaded = false;

  double quantityOf(Ingredient i) => _qty[i.id] ?? 0;

  Future<void> load() async {
    _userId = await AuthService.instance.getCurrentUserId();
    _qty.clear();
    if (_userId != null) {
      final rows = await DatabaseHelper.instance.getUserPantryItems(_userId!);
      // Rows are stored by name; map them back to ids case-insensitively.
      final byName = {for (final i in allIngredients) i.name.toLowerCase(): i.id};
      for (final row in rows) {
        final id = byName[row.ingredientName.toLowerCase()];
        if (id != null) _qty[id] = row.quantity;
      }
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> setQuantity(Ingredient i, double value) async {
    final v = value < 0 ? 0.0 : value;
    _qty[i.id] = v;
    notifyListeners();
    if (_userId == null) return;
    await DatabaseHelper.instance.updateUserPantryItem(
      UserPantryItem(
        id: '${_userId}_${i.name}',
        userId: _userId!,
        ingredientName: i.name,
        quantity: v,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> increment(Ingredient i) => setQuantity(i, quantityOf(i) + i.pantryStep);
  Future<void> decrement(Ingredient i) => setQuantity(i, quantityOf(i) - i.pantryStep);

  /// Takes what a cooked recipe used out of the pantry.
  Future<void> consume(Recipe r, int servings) async {
    for (final i in r.getScaledIngredients(servings)) {
      final base = allIngredients.firstWhere((a) => a.id == i.id, orElse: () => i);
      await setQuantity(base, quantityOf(base) - i.quantity);
    }
  }

  RecipeMatch match(Recipe r, {int? servings}) {
    final scaled = r.getScaledIngredients(servings ?? r.baseServings);
    return RecipeMatch(
      r,
      [for (final i in scaled) IngredientCheck(i, i.quantity, _qty[i.id] ?? 0)],
    );
  }

  /// All recipes, best coverage first, then fewest missing, then quickest.
  List<RecipeMatch> rankedMatches() {
    final list = dummyRecipes.map((r) => match(r)).toList();
    list.sort((a, b) {
      final byRatio = b.ratio.compareTo(a.ratio);
      if (byRatio != 0) return byRatio;
      final byMissing = a.missing.length.compareTo(b.missing.length);
      if (byMissing != 0) return byMissing;
      return a.recipe.timeMinutes.compareTo(b.recipe.timeMinutes);
    });
    return list;
  }

  int get readyCount => dummyRecipes.where((r) => match(r).isReady).length;
}

/// "2 eggs" not "2.0 pcs"; "1½" for half pieces; grams and ml rounded to 5.
String formatQty(Ingredient i, double q) {
  if (i.isCounted) {
    final half = (q * 2).round() / 2;
    final whole = half.floor();
    final hasHalf = half - whole > 0;
    final n = whole == 0 && hasHalf ? '½' : '$whole${hasHalf ? '½' : ''}';
    return i.unit == 'slices' ? '$n slices' : n;
  }
  final rounded = q >= 100 ? (q / 10).round() * 10 : (q / 5).round() * 5;
  return '$rounded ${i.shortUnit}';
}
