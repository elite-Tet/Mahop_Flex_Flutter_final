import 'package:flutter/material.dart';

import '../../logic/pantry_store.dart';
import '../../models/recipe.dart';
import '../../theme/app_theme.dart';
import '../widgets/board.dart';
import 'cook_mode_page.dart';

/// Recipe: what you need at the chosen servings vs what your pantry has.
class RecipeDetailPage extends StatefulWidget {
  final Recipe recipe;

  const RecipeDetailPage({super.key, required this.recipe});

  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  late int _servings = widget.recipe.baseServings;

  void _startCooking() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CookModePage(recipe: widget.recipe, servings: _servings)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.recipe;
    final store = PantryStore.instance;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final m = store.match(r, servings: _servings);
        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 230,
                pinned: true,
                backgroundColor: AppColors.bg,
                leading: Padding(
                  padding: const EdgeInsets.all(6),
                  child: IconButton.filled(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    tooltip: 'Back',
                    style: IconButton.styleFrom(backgroundColor: AppColors.bg, foregroundColor: AppColors.ink),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Image.asset(
                    r.image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: AppColors.slat),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                sliver: SliverList.list(
                  children: [
                    Text(r.title, style: AppText.display(36)),
                    const SizedBox(height: 14),
                    _Facts(
                      minutes: r.getScaledTime(_servings),
                      kcal: r.getTotalCalories(_servings),
                      steps: r.steps.length,
                    ),
                    const SizedBox(height: 12),
                    _MatchTicket(match: m, servings: _servings),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Servings', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                              Text('Amounts update below', style: TextStyle(color: AppColors.dim, fontSize: 12)),
                            ],
                          ),
                        ),
                        QtyStepper(
                          value: '$_servings ${_servings == 1 ? 'person' : 'people'}',
                          onMinus: _servings > 1 ? () => setState(() => _servings--) : null,
                          onPlus: _servings < 12 ? () => setState(() => _servings++) : null,
                          minusLabel: 'Fewer servings',
                          plusLabel: 'More servings',
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    for (final c in m.checks) _IngredientLine(check: c),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.line))),
              child: FilledButton.icon(
                onPressed: r.steps.isEmpty ? null : _startCooking,
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(m.isReady ? 'Start cooking' : 'Cook anyway'),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Facts extends StatelessWidget {
  final int minutes;
  final int kcal;
  final int steps;

  const _Facts({required this.minutes, required this.kcal, required this.steps});

  @override
  Widget build(BuildContext context) {
    Widget cell(String v, String l) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(v, style: AppText.display(22)),
                const SizedBox(height: 2),
                Text(l.toUpperCase(), style: AppText.label.copyWith(fontSize: 10)),
              ],
            ),
          ),
        );
    const divider = SizedBox(height: 40, child: VerticalDivider(width: 1));
    return BoardPanel(
      padding: EdgeInsets.zero,
      child: Row(children: [cell('$minutes', 'min'), divider, cell('$kcal', 'kcal total'), divider, cell('$steps', 'steps')]),
    );
  }
}

/// Ticket with punched notches: READY, or how many you're missing.
class _MatchTicket extends StatelessWidget {
  final RecipeMatch match;
  final int servings;

  const _MatchTicket({required this.match, required this.servings});

  @override
  Widget build(BuildContext context) {
    final ready = match.isReady;
    return ClipPath(
      clipper: const _TicketClipper(),
      child: Container(
        color: AppColors.panel,
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 14),
        child: Row(
          children: [
            Text(
              ready ? 'READY' : '${match.haveCount}/${match.total}',
              style: AppText.display(38, color: ready ? AppColors.signalText : AppColors.warn),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    ready ? 'All ${match.total} in pantry' : 'Missing ${match.missing.length}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    ready ? 'for $servings ${servings == 1 ? 'serving' : 'servings'}' : match.missing.map((c) => c.ingredient.name).join(', '),
                    textAlign: TextAlign.right,
                    style: const TextStyle(color: AppColors.dim, fontSize: 12.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TicketClipper extends CustomClipper<Path> {
  const _TicketClipper();

  @override
  Path getClip(Size size) {
    const r = 9.0;
    final body = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(AppRadius.board)));
    final notches = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, size.height / 2), radius: r))
      ..addOval(Rect.fromCircle(center: Offset(size.width, size.height / 2), radius: r));
    return Path.combine(PathOperation.difference, body, notches);
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _IngredientLine extends StatelessWidget {
  final IngredientCheck check;

  const _IngredientLine({required this.check});

  @override
  Widget build(BuildContext context) {
    final i = check.ingredient;
    final ok = check.isEnough;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 18,
            color: ok ? AppColors.signal : AppColors.warn,
            semanticLabel: ok ? 'In pantry' : 'Missing',
          ),
          const SizedBox(width: 10),
          IngredientThumb(i, size: 32),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(i.name, style: const TextStyle(fontSize: 15)),
                if (!ok)
                  Text(
                    check.have > 0 ? 'Short by ${formatQty(i, check.shortBy)}' : 'Not in pantry',
                    style: const TextStyle(color: AppColors.warn, fontSize: 12),
                  ),
              ],
            ),
          ),
          Text(
            formatQty(i, check.needed),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, fontFeatures: [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
  }
}
