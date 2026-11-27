import 'package:flutter/material.dart';

import '../../logic/pantry_store.dart';
import '../../models/ingredient.dart';
import '../../theme/app_theme.dart';

/// White rounded panel that groups rows, like a slat on the board.
class BoardPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const BoardPanel({super.key, required this.child, this.padding = const EdgeInsets.all(6)});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(AppRadius.board),
        border: Border.all(color: AppColors.line),
      ),
      child: child,
    );
  }
}

/// Uppercase section label with optional right-hand text.
class SectionLabel extends StatelessWidget {
  final String text;
  final String? trailing;

  const SectionLabel(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(text.toUpperCase(), style: AppText.label)),
        if (trailing != null) Text(trailing!.toUpperCase(), style: AppText.label),
      ],
    );
  }
}

/// Ingredient photo, or a letter tile when there is no photo.
class IngredientThumb extends StatelessWidget {
  final Ingredient ingredient;
  final double size;

  const IngredientThumb(this.ingredient, {super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      color: AppColors.slat,
      child: Text(
        ingredient.name[0],
        style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.dim, fontSize: size * 0.4),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.22),
      child: ingredient.hasImage
          ? Container(
              color: Colors.white,
              width: size,
              height: size,
              child: Image.asset(ingredient.image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => tile),
            )
          : tile,
    );
  }
}

/// READY / NEED 1 / 2/4 chip for a recipe row.
class MatchChip extends StatelessWidget {
  final RecipeMatch match;

  const MatchChip(this.match, {super.key});

  @override
  Widget build(BuildContext context) {
    final String top;
    final String bottom;
    final Color bg;
    final Color fg;
    BoxBorder? border;

    if (match.isReady) {
      top = 'READY';
      bottom = '${match.haveCount}/${match.total}';
      bg = AppColors.signal;
      fg = Colors.white;
    } else if (match.missing.length == 1) {
      top = 'NEED 1';
      bottom = match.missing.first.ingredient.name;
      bg = Colors.transparent;
      fg = AppColors.warn;
      border = Border.all(color: AppColors.warn, width: 1.5);
    } else {
      top = '${match.haveCount}/${match.total}';
      bottom = 'in pantry';
      bg = Colors.transparent;
      fg = AppColors.dim;
      border = Border.all(color: AppColors.line, width: 1.5);
    }

    return Container(
      constraints: const BoxConstraints(minWidth: 64),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(color: bg, border: border, borderRadius: BorderRadius.circular(AppRadius.chip)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(top, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.6)),
          Text(bottom, style: TextStyle(color: fg, fontSize: 10)),
        ],
      ),
    );
  }
}

/// − value + control. Buttons are 40x40 so they're easy to hit.
class QtyStepper extends StatelessWidget {
  final String value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  final String minusLabel;
  final String plusLabel;

  const QtyStepper({
    super.key,
    required this.value,
    required this.onMinus,
    required this.onPlus,
    this.minusLabel = 'Less',
    this.plusLabel = 'More',
  });

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData icon, VoidCallback? onTap, String label) => IconButton(
          onPressed: onTap,
          icon: Icon(icon, size: 18),
          tooltip: label,
          color: AppColors.ink,
          disabledColor: AppColors.dim.withValues(alpha: 0.4),
          constraints: const BoxConstraints.tightFor(width: 40, height: 40),
          padding: EdgeInsets.zero,
        );

    return Container(
      decoration: BoxDecoration(color: AppColors.slat, borderRadius: BorderRadius.circular(AppRadius.chip)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn(Icons.remove, onMinus, minusLabel),
          SizedBox(
            width: 68,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, fontFeatures: [FontFeature.tabularFigures()]),
            ),
          ),
          btn(Icons.add, onPlus, plusLabel),
        ],
      ),
    );
  }
}

String timeOfDayGreeting() {
  final h = DateTime.now().hour;
  if (h < 12) return 'Good morning';
  if (h < 18) return 'Good afternoon';
  return 'Good evening';
}
