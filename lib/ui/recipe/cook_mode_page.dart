import 'dart:async';

import 'package:flutter/material.dart';

import '../../logic/pantry_store.dart';
import '../../models/recipe.dart';
import '../../theme/app_theme.dart';
import '../widgets/board.dart';

/// One step per screen, big type, optional timer.
/// The last step leads to a "Done" screen that offers to update the pantry.
class CookModePage extends StatefulWidget {
  final Recipe recipe;
  final int servings;

  const CookModePage({super.key, required this.recipe, required this.servings});

  @override
  State<CookModePage> createState() => _CookModePageState();
}

class _CookModePageState extends State<CookModePage> {
  int _step = 0;
  bool _done = false;
  Timer? _timer;
  int _secondsLeft = 0;

  List<RecipeStep> get _steps => widget.recipe.steps;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _go(int delta) {
    _timer?.cancel();
    setState(() {
      _secondsLeft = 0;
      if (_step + delta >= _steps.length) {
        _done = true;
      } else {
        _step = (_step + delta).clamp(0, _steps.length - 1);
      }
    });
  }

  void _toggleTimer(int minutes) {
    if (_timer?.isActive ?? false) {
      _timer!.cancel();
      setState(() => _secondsLeft = 0);
      return;
    }
    setState(() => _secondsLeft = minutes * 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) {
        t.cancel();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Timer done')));
      }
    });
  }

  Future<void> _finish({required bool updatePantry}) async {
    if (updatePantry) {
      await PantryStore.instance.consume(widget.recipe, widget.servings);
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).popUntil((route) => route.isFirst);
    messenger.showSnackBar(
      SnackBar(content: Text(updatePantry ? 'Pantry updated. Enjoy your ${widget.recipe.title}!' : 'Enjoy your ${widget.recipe.title}!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.close), tooltip: 'Exit cook mode', onPressed: () => Navigator.pop(context)),
        title: Text(widget.recipe.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(child: _done ? _doneView() : _stepView()),
    );
  }

  Widget _stepView() {
    final step = _steps[_step];
    final timerOn = _timer?.isActive ?? false;
    final needs = widget.recipe
        .getScaledIngredients(widget.servings)
        .map((i) => '${formatQty(i, i.quantity)} ${i.name.toLowerCase()}')
        .join(', ');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel('${widget.servings} servings', trailing: 'Step ${_step + 1} of ${_steps.length}'),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < _steps.length; i++)
                Expanded(
                  child: Container(
                    height: 5,
                    margin: EdgeInsets.only(right: i == _steps.length - 1 ? 0 : 4),
                    decoration: BoxDecoration(
                      color: i <= _step ? AppColors.signal : AppColors.slat,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text((_step + 1).toString().padLeft(2, '0'), style: AppText.display(110, color: AppColors.signalText)),
                  const SizedBox(height: 12),
                  Text(step.text, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, height: 1.3)),
                  if (step.minutes != null) ...[
                    const SizedBox(height: 18),
                    OutlinedButton.icon(
                      onPressed: () => _toggleTimer(step.minutes!),
                      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                      icon: Icon(timerOn ? Icons.stop_rounded : Icons.timer_outlined),
                      label: Text(timerOn ? _fmtTimer(_secondsLeft) : 'Start ${step.minutes}:00 timer'),
                    ),
                  ],
                  const SizedBox(height: 20),
                  BoardPanel(
                    padding: const EdgeInsets.all(12),
                    child: Text('You need: $needs', style: const TextStyle(color: AppColors.dim, fontSize: 13)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(onPressed: _step == 0 ? null : () => _go(-1), child: const Text('Back')),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: () => _go(1),
                  child: Text(_step == _steps.length - 1 ? 'Finish' : 'Next step'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _doneView() {
    final store = PantryStore.instance;
    final m = store.match(widget.recipe, servings: widget.servings);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Done.', style: AppText.display(72, color: AppColors.signalText)),
          const SizedBox(height: 8),
          const Text('Take what you used out of the pantry?', style: TextStyle(fontSize: 17)),
          const SizedBox(height: 14),
          BoardPanel(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                for (final c in m.checks)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(child: Text(c.ingredient.name)),
                        Text(
                          c.have > 0 ? formatQty(c.ingredient, c.have) : '0',
                          style: const TextStyle(color: AppColors.dim, decoration: TextDecoration.lineThrough),
                        ),
                        const Text('  →  ', style: TextStyle(color: AppColors.dim)),
                        Text(
                          formatQty(c.ingredient, (c.have - c.needed).clamp(0, double.infinity)),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const Spacer(),
          FilledButton(onPressed: () => _finish(updatePantry: true), child: const Text('Update pantry')),
          const SizedBox(height: 10),
          OutlinedButton(onPressed: () => _finish(updatePantry: false), child: const Text('Skip')),
        ],
      ),
    );
  }

  String _fmtTimer(int s) => '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}  ·  Stop';
}
