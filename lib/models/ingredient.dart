class Ingredient {
  final String id;
  final String name; // e.g., "Eggs", "Flour"
  final String unit; // e.g., "pcs", "grams", "ml"
  final double quantity; // numeric quantity
  final String image;

  Ingredient({
    required this.id,
    required this.name,
    required this.unit,
    required this.quantity,
    required this.image,
  });

  /// Short unit for display ("grams" -> "g").
  String get shortUnit => unit == 'grams' ? 'g' : unit;

  /// True for things you count (eggs, slices) rather than weigh or pour.
  bool get isCounted => unit == 'pcs' || unit == 'slices';

  /// How much one tap of +/- changes the pantry amount, in this unit.
  double get pantryStep {
    if (isCounted) return 1;
    if (unit == 'ml') return 50;
    // grams: small step for things used by the spoonful
    return quantity <= 25 ? 10 : (quantity <= 100 ? 25 : 50);
  }

  bool get hasImage => image.isNotEmpty;

  // Convert to Map for database INSERT
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'unit': unit,
      'quantity': quantity,
      'image': image,
    };
  }

  // Create from Map (database SELECT)
  factory Ingredient.fromMap(Map<String, dynamic> map) {
    return Ingredient(
      id: map['id'] as String,
      name: map['name'] as String,
      unit: map['unit'] as String,
      quantity: (map['quantity'] as num).toDouble(),
      image: map['image'] as String,
    );
  }
}
