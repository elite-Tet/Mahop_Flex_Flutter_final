import 'package:flutter/material.dart';

import '../../data/database/database_helper.dart';
import '../../logic/pantry_store.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../recipe/recipe_detail_page.dart';
import '../widgets/board.dart';

enum _Filter { all, ready, needOne }

/// Cook tab: every recipe, sorted by how much of it your pantry covers.
class MainScreen extends StatefulWidget {
  final VoidCallback? onOpenPantry;

  const MainScreen({super.key, this.onOpenPantry});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final _searchController = TextEditingController();
  final _store = PantryStore.instance;
  String _query = '';
  _Filter _filter = _Filter.all;
  String? _username;

  @override
  void initState() {
    super.initState();
    _loadUser(); // once, not on every rebuild
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim().toLowerCase());
    });
  }

  Future<void> _loadUser() async {
    final id = await AuthService.instance.getCurrentUserId();
    if (id == null) return;
    final user = await DatabaseHelper.instance.getUserById(id);
    if (mounted && user != null) setState(() => _username = user.username);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<RecipeMatch> _visible() {
    return _store.rankedMatches().where((m) {
      final r = m.recipe;
      final matchesQuery = _query.isEmpty ||
          r.title.toLowerCase().contains(_query) ||
          r.ingredients.any((i) => i.name.toLowerCase().contains(_query));
      final matchesFilter = switch (_filter) {
        _Filter.all => true,
        _Filter.ready => m.isReady,
        _Filter.needOne => m.missing.length == 1,
      };
      return matchesQuery && matchesFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final ready = _store.readyCount;
          final list = _visible();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Text(
                _username == null ? timeOfDayGreeting() : '${timeOfDayGreeting()}, $_username',
                style: const TextStyle(color: AppColors.dim, fontSize: 14),
              ),
              const SizedBox(height: 6),
              Text.rich(
                TextSpan(
                  style: AppText.display(34),
                  children: ready == 0
                      ? const [TextSpan(text: 'Add a few things to your pantry.')]
                      : [
                          const TextSpan(text: 'You can cook '),
                          TextSpan(text: '$ready', style: const TextStyle(color: AppColors.signalText)),
                          TextSpan(text: ready == 1 ? ' dish now.' : ' dishes now.'),
                        ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'Search recipes or ingredients',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  _chip('All', _Filter.all),
                  _chip('Ready', _Filter.ready),
                  _chip('Need 1', _Filter.needOne),
                ],
              ),
              const SizedBox(height: 14),
              if (list.isEmpty)
                _empty()
              else
                BoardPanel(
                  child: Column(children: [for (final m in list) _RecipeRow(match: m)]),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _chip(String label, _Filter f) {
    final on = _filter == f;
    return ChoiceChip(
      label: Text(label),
      selected: on,
      showCheckmark: false,
      onSelected: (_) => setState(() => _filter = f),
      selectedColor: AppColors.signal,
      backgroundColor: AppColors.slat,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.chip)),
      labelStyle: TextStyle(fontWeight: FontWeight.w600, color: on ? Colors.white : AppColors.ink),
    );
  }

  Widget _empty() {
    final searching = _query.isNotEmpty;
    return BoardPanel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(searching ? 'No recipes match "$_query".' : 'Nothing here yet.', style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            searching ? 'Try an ingredient name, like "eggs".' : 'Add what you have in the Pantry tab to see what you can cook.',
            style: const TextStyle(color: AppColors.dim),
          ),
          if (!searching && widget.onOpenPantry != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: widget.onOpenPantry, child: const Text('Open pantry')),
          ],
        ],
      ),
    );
  }
}

class _RecipeRow extends StatelessWidget {
  final RecipeMatch match;

  const _RecipeRow({required this.match});

  @override
  Widget build(BuildContext context) {
    final r = match.recipe;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.board - 4),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => RecipeDetailPage(recipe: r)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.asset(
                r.image,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(width: 56, height: 56, color: AppColors.slat),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.title, style: AppText.display(19), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 3),
                  Text(
                    '${r.timeMinutes} min · ${r.caloriesPerServing} kcal',
                    style: const TextStyle(color: AppColors.dim, fontSize: 12.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            MatchChip(match),
          ],
        ),
      ),
    );
  }
}
