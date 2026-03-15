import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/food_data.dart';
import '../data/nutrition_store.dart';
import '../theme/colors.dart';
import '../theme/widgets.dart';

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});
  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  int? _addingMeal; // which meal is open for adding

  @override
  Widget build(BuildContext context) {
    final store = context.watch<NutritionStore>();
    final kcal = store.todayCalories();
    final goal = store.goalCalories;
    final ratio = (kcal / goal).clamp(0.0, 1.0);
    final remaining = goal - kcal;

    return Scaffold(
      backgroundColor: blush50,
      body: Stack(children: [
        CustomScrollView(slivers: [
          // Header
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(gradient: headerGradient),
              padding: const EdgeInsets.fromLTRB(24, 64, 24, 28),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('HOJE', style: TextStyle(fontSize: 11, color: mocha200, letterSpacing: 2)),
                const SizedBox(height: 4),
                const Text('Nutrição', style: TextStyle(fontFamily: 'Georgia',
                  fontSize: 28, fontWeight: FontWeight.bold, color: blush50)),
              ]),
            ),
          ),

          // Calorie ring card
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverToBoxAdapter(child: GlassCard(
              padding: const EdgeInsets.all(20),
              child: Row(children: [
                // Ring
                SizedBox(width: 90, height: 90, child: Stack(alignment: Alignment.center, children: [
                  SizedBox(width: 90, height: 90, child: CircularProgressIndicator(
                    value: ratio, strokeWidth: 8,
                    backgroundColor: lightGray,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      kcal > goal ? terra600 : mocha800),
                    strokeCap: StrokeCap.round)),
                  Column(mainAxisSize: MainAxisSize.min, children: [
                    Text('$kcal', style: const TextStyle(
                      fontFamily: 'Georgia', fontSize: 20,
                      fontWeight: FontWeight.bold, color: mocha800)),
                    const Text('kcal', style: TextStyle(fontSize: 10, color: midGray)),
                  ]),
                ])),
                const SizedBox(width: 20),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(remaining >= 0
                    ? '$remaining kcal restantes'
                    : '${-remaining} kcal acima do objetivo',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,
                      color: remaining >= 0 ? charcoal : terra600)),
                  const SizedBox(height: 6),
                  Text('Objetivo: $goal kcal', style: const TextStyle(fontSize: 12, color: midGray)),
                  const SizedBox(height: 12),
                  // Macros row
                  Row(children: [
                    _MacroChip('P', '${store.todayProtein().toInt()}g', mocha600),
                    const SizedBox(width: 8),
                    _MacroChip('H', '${store.todayCarbs().toInt()}g', terra500),
                    const SizedBox(width: 8),
                    _MacroChip('G', '${store.todayFat().toInt()}g', mocha400),
                  ]),
                ])),
                // Edit goal
                GestureDetector(
                  onTap: () => _editGoal(context, store),
                  child: const Icon(Icons.tune, color: midGray, size: 20)),
              ]),
            )),
          ),

          // Meals
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
            sliver: SliverList(delegate: SliverChildBuilderDelegate((ctx, i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _MealCard(
                  mealIndex: i, store: store,
                  onAdd: () => setState(() => _addingMeal = i),
                ),
              );
            }, childCount: mealNames.length)),
          ),
        ]),

        // Food picker sheet
        if (_addingMeal != null)
          _FoodPickerSheet(
            mealIndex: _addingMeal!,
            onClose: () => setState(() => _addingMeal = null),
          ),
      ]),
    );
  }

  void _editGoal(BuildContext context, NutritionStore store) {
    final ctrl = TextEditingController(text: '${store.goalCalories}');
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Objetivo de calorias'),
      content: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        textDirection: TextDirection.ltr,
        decoration: const InputDecoration(suffixText: 'kcal'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: mocha800),
          onPressed: () {
            final val = int.tryParse(ctrl.text);
            if (val != null && val > 0) store.setGoal(val);
            Navigator.pop(context);
          },
          child: const Text('Guardar', style: TextStyle(color: warmWhite))),
      ],
    ));
  }
}

// ── Meal card ─────────────────────────────────────────────────────────────────

class _MealCard extends StatefulWidget {
  final int mealIndex;
  final NutritionStore store;
  final VoidCallback onAdd;
  const _MealCard({required this.mealIndex, required this.store, required this.onAdd});
  @override
  State<_MealCard> createState() => _MealCardState();
}

class _MealCardState extends State<_MealCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final entries = widget.store.entriesForMeal(widget.mealIndex);
    final kcal = widget.store.mealCalories(widget.mealIndex);

    return GlassCard(
      radius: 18,
      child: Column(children: [
        // Header row
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(children: [
              Text(mealEmojis[widget.mealIndex],
                style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(mealNames[widget.mealIndex], style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w600, color: charcoal)),
                if (kcal > 0)
                  Text('$kcal kcal · ${entries.length} item${entries.length != 1 ? 's' : ''}',
                    style: const TextStyle(fontSize: 12, color: midGray)),
              ])),
              GestureDetector(
                onTap: widget.onAdd,
                child: Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(color: mocha800, borderRadius: BorderRadius.circular(50)),
                  alignment: Alignment.center,
                  child: const Icon(Icons.add, color: warmWhite, size: 18))),
              const SizedBox(width: 8),
              Icon(_expanded ? Icons.expand_less : Icons.expand_more,
                color: midGray, size: 20),
            ]),
          ),
        ),

        // Food entries
        if (_expanded && entries.isNotEmpty) ...[
          const Divider(color: lightGray, height: 1, indent: 16, endIndent: 16),
          ...entries.asMap().entries.map((e) => _FoodEntryRow(
            entry: e.value,
            onDelete: () => widget.store.removeEntry(
              widget.store.todayEntries().indexOf(e.value)),
          )),
        ],
      ]),
    );
  }
}

class _FoodEntryRow extends StatelessWidget {
  final FoodEntry entry;
  final VoidCallback onDelete;
  const _FoodEntryRow({required this.entry, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('${entry.foodName}${entry.date}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        color: terra600.withOpacity(0.1),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete_outline, color: terra600)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Row(children: [
          Text(entry.emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(entry.foodName, style: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.w500, color: charcoal)),
            Text(entry.portionLabel, style: const TextStyle(fontSize: 12, color: midGray)),
          ])),
          Text('${entry.calories} kcal',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: mocha800)),
        ]),
      ),
    );
  }
}

// ── Food picker sheet ─────────────────────────────────────────────────────────

class _FoodPickerSheet extends StatefulWidget {
  final int mealIndex;
  final VoidCallback onClose;
  const _FoodPickerSheet({required this.mealIndex, required this.onClose});
  @override
  State<_FoodPickerSheet> createState() => _FoodPickerSheetState();
}

class _FoodPickerSheetState extends State<_FoodPickerSheet> {
  String _search = '';
  String _category = 'Todos';
  Food? _selected;
  int _portionIndex = 0;

  List<Food> get _filtered {
    return foods.where((f) {
      final matchCat = _category == 'Todos' || f.category == _category;
      final matchSearch = _search.isEmpty ||
        f.name.toLowerCase().contains(_search.toLowerCase());
      return matchCat && matchSearch;
    }).toList();
  }

  void _addFood(BuildContext context) {
    if (_selected == null) return;
    final portion = _selected!.portions[_portionIndex];
    context.read<NutritionStore>().addEntry(FoodEntry(
      foodName: _selected!.name,
      emoji: _selected!.emoji,
      portionLabel: portion.label,
      calories: portion.calories,
      protein: portion.protein,
      carbs: portion.carbs,
      fat: portion.fat,
      mealIndex: widget.mealIndex,
      date: DateTime.now(),
    ));
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onClose,
      child: Container(
        color: mocha900.withOpacity(0.5),
        alignment: Alignment.bottomCenter,
        child: GestureDetector(
          onTap: () {},
          child: Container(
            height: MediaQuery.of(context).size.height * 0.85,
            decoration: const BoxDecoration(
              color: blush50,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
            child: Column(children: [
              const SizedBox(height: 12),
              Container(width: 40, height: 4,
                decoration: BoxDecoration(color: mocha400,
                  borderRadius: BorderRadius.circular(50))),
              const SizedBox(height: 16),

              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(children: [
                  Text('Adicionar a ${mealNames[widget.mealIndex]}',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: charcoal)),
                  const Spacer(),
                  GestureDetector(onTap: widget.onClose,
                    child: const Icon(Icons.close, color: midGray)),
                ]),
              ),
              const SizedBox(height: 14),

              // Search
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  onChanged: (v) => setState(() { _search = v; _selected = null; }),
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    hintText: 'Pesquisar alimento...',
                    prefixIcon: const Icon(Icons.search, color: midGray, size: 20),
                    filled: true, fillColor: warmWhite,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
                ),
              ),
              const SizedBox(height: 10),

              // Category pills
              SizedBox(height: 36, child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final sel = _category == categories[i];
                  return GestureDetector(
                    onTap: () => setState(() { _category = categories[i]; _selected = null; }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: sel ? mocha800 : warmWhite,
                        borderRadius: BorderRadius.circular(50)),
                      child: Text(categories[i], style: TextStyle(
                        fontSize: 13, color: sel ? warmWhite : midGray,
                        fontWeight: sel ? FontWeight.w600 : FontWeight.normal))),
                  );
                },
              )),
              const SizedBox(height: 10),

              // Food list or portion picker
              Expanded(child: _selected == null
                ? ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _filtered.length,
                    separatorBuilder: (_, __) => const Divider(color: lightGray, height: 1),
                    itemBuilder: (_, i) {
                      final food = _filtered[i];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                        leading: Text(food.emoji, style: const TextStyle(fontSize: 24)),
                        title: Text(food.name, style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w500, color: charcoal)),
                        subtitle: Text('${food.defaultPortion.calories} kcal · ${food.defaultPortion.label}',
                          style: const TextStyle(fontSize: 12, color: midGray)),
                        trailing: const Icon(Icons.chevron_right, color: midGray),
                        onTap: () => setState(() { _selected = food; _portionIndex = 0; }),
                      );
                    })
                : _PortionPicker(
                    food: _selected!,
                    portionIndex: _portionIndex,
                    onPortionChanged: (i) => setState(() => _portionIndex = i),
                    onBack: () => setState(() => _selected = null),
                    onAdd: () => _addFood(context),
                  ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

// ── Portion picker ────────────────────────────────────────────────────────────

class _PortionPicker extends StatelessWidget {
  final Food food;
  final int portionIndex;
  final ValueChanged<int> onPortionChanged;
  final VoidCallback onBack, onAdd;
  const _PortionPicker({required this.food, required this.portionIndex,
    required this.onPortionChanged, required this.onBack, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final portion = food.portions[portionIndex];
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(children: [
          GestureDetector(onTap: onBack,
            child: const Icon(Icons.arrow_back_ios, size: 18, color: midGray)),
          const SizedBox(width: 8),
          Text(food.emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 8),
          Expanded(child: Text(food.name, style: const TextStyle(
            fontSize: 16, fontWeight: FontWeight.bold, color: charcoal))),
        ]),
      ),
      const SizedBox(height: 16),

      // Calorie display
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: mocha900, borderRadius: BorderRadius.circular(18)),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${portion.calories}', style: const TextStyle(
              fontFamily: 'Georgia', fontSize: 36,
              fontWeight: FontWeight.bold, color: warmWhite)),
            const Text('calorias', style: TextStyle(fontSize: 13, color: mocha200)),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('P: ${portion.protein.toStringAsFixed(1)}g',
              style: const TextStyle(fontSize: 12, color: mocha200)),
            Text('H: ${portion.carbs.toStringAsFixed(1)}g',
              style: const TextStyle(fontSize: 12, color: mocha200)),
            Text('G: ${portion.fat.toStringAsFixed(1)}g',
              style: const TextStyle(fontSize: 12, color: mocha200)),
          ]),
        ]),
      ),
      const SizedBox(height: 16),

      // Portion selector
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('QUANTIDADE', style: TextStyle(fontSize: 11, color: midGray, letterSpacing: 1.5)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: food.portions.asMap().entries.map((e) {
            final sel = e.key == portionIndex;
            return GestureDetector(
              onTap: () => onPortionChanged(e.key),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: sel ? mocha800 : warmWhite,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: sel ? mocha800 : lightGray)),
                child: Text(e.value.label, style: TextStyle(
                  fontSize: 13, color: sel ? warmWhite : charcoal,
                  fontWeight: sel ? FontWeight.w600 : FontWeight.normal))),
            );
          }).toList()),
        ]),
      ),

      const SizedBox(height: 24),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: PillButton(text: '+ Adicionar', onTap: onAdd),
      ),
    ]));
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

class _MacroChip extends StatelessWidget {
  final String label, value;
  final Color color;
  const _MacroChip(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold)),
        const SizedBox(width: 3),
        Text(value, style: TextStyle(fontSize: 11, color: color)),
      ]),
    );
  }
}