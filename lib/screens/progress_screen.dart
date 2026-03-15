import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../data/progress_store.dart';
import '../data/app_store.dart';
import '../theme/colors.dart';
import '../theme/widgets.dart';

const _totalWeeks = 20;

String _phaseLabel(int wi) {
  if (wi < 8) return 'Fase 1 — Adaptacao';
  if (wi < 16) return 'Fase 2 — Progressao';
  return 'Fase 3 — Consolidacao';
}

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});
  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> with SingleTickerProviderStateMixin {
  int? _sheetMonth;
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressStore>();
    final app = context.watch<AppStore>();

    return Scaffold(
      backgroundColor: blush50,
      body: Stack(children: [
        NestedScrollView(
          headerSliverBuilder: (ctx, _) => [
            SliverToBoxAdapter(
              child: Container(
                decoration: BoxDecoration(gradient: headerGradient),
                padding: const EdgeInsets.fromLTRB(24, 64, 24, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('O teu caminho', style: TextStyle(fontSize: 11, color: mocha200, letterSpacing: 1.5)),
                  const SizedBox(height: 4),
                  const Text('Progresso', style: TextStyle(fontFamily: 'Georgia',
                    fontSize: 26, fontWeight: FontWeight.bold, color: blush50)),
                  const SizedBox(height: 16),
                  TabBar(
                    controller: _tab,
                    labelColor: warmWhite,
                    unselectedLabelColor: warmWhite.withOpacity(0.55),
                    indicatorColor: warmWhite,
                    indicatorSize: TabBarIndicatorSize.label,
                    labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    unselectedLabelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                    tabs: const [Tab(text: 'Treinos'), Tab(text: 'Peso'), Tab(text: 'Fotos')],
                  ),
                ]),
              ),
            ),
          ],
          body: TabBarView(controller: _tab, children: [
            // Tab 1: Training progress
            _TrainingTab(progress: progress, app: app),
            // Tab 2: Body weight
            _WeightTab(app: app),
            // Tab 3: Photos
            _PhotosTab(progress: progress, onTap: (m) => setState(() => _sheetMonth = m)),
          ]),
        ),
        if (_sheetMonth != null)
          _PhotoSheet(monthIndex: _sheetMonth!, store: progress, onClose: () => setState(() => _sheetMonth = null)),
      ]),
    );
  }
}

// ── Tab 1: Training ──────────────────────────────────────────────────────────
class _TrainingTab extends StatelessWidget {
  final ProgressStore progress;
  final AppStore app;
  const _TrainingTab({required this.progress, required this.app});

  @override
  Widget build(BuildContext context) {
    final ratio = progress.overallRatio;
    return ListView(padding: const EdgeInsets.all(20), children: [
      // Overall ring card
      GlassCard(padding: const EdgeInsets.all(20), child: Column(children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Treinos concluidos', style: TextStyle(fontSize: 13, color: midGray)),
            RichText(text: TextSpan(children: [
              TextSpan(text: '${progress.totalChecked}', style: const TextStyle(
                fontFamily: 'Georgia', fontSize: 26, fontWeight: FontWeight.bold, color: mocha800)),
              const TextSpan(text: ' / 80', style: TextStyle(fontSize: 15, color: midGray)),
            ])),
          ])),
          _Ring(ratio),
        ]),
        const SizedBox(height: 14),
        ClipRRect(borderRadius: BorderRadius.circular(50),
          child: LinearProgressIndicator(value: ratio, minHeight: 10,
            backgroundColor: lightGray,
            valueColor: const AlwaysStoppedAnimation<Color>(mocha800))),
        const SizedBox(height: 6),
        Align(alignment: Alignment.centerLeft,
          child: Text('${(ratio*100).toInt()}% do plano concluido',
            style: const TextStyle(fontSize: 12, color: midGray))),
      ])),

      const SizedBox(height: 16),

      // Workouts per week mini chart
      if (app.workoutsPerWeek.isNotEmpty) ...[
        const SectionLabel('TREINOS POR SEMANA'),
        const SizedBox(height: 10),
        GlassCard(padding: const EdgeInsets.all(16), child: _WeekChart(app.workoutsPerWeek)),
        const SizedBox(height: 16),
      ],

      // History
      const SectionLabel('HISTORICO'),
      const SizedBox(height: 10),
      if (app.workoutHistory.isEmpty)
        const Center(child: Padding(
          padding: EdgeInsets.all(20),
          child: Text('Ainda sem treinos registados. Vai treinar! 💪',
            style: TextStyle(color: midGray), textAlign: TextAlign.center)))
      else
        ...app.workoutHistory.take(10).map((r) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _HistoryCard(r),
        )),

      // Weeks
      const SizedBox(height: 8),
      const SectionLabel('SEMANAS'),
      const SizedBox(height: 10),
      ...List.generate(_totalWeeks, (wi) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _WeekCard(weekIndex: wi, store: progress),
      )),
    ]);
  }
}

class _Ring extends StatelessWidget {
  final double ratio;
  const _Ring(this.ratio);
  @override
  Widget build(BuildContext context) {
    return SizedBox(width: 72, height: 72, child: Stack(alignment: Alignment.center, children: [
      SizedBox(width: 72, height: 72,
        child: CircularProgressIndicator(value: ratio, strokeWidth: 7,
          backgroundColor: lightGray,
          valueColor: const AlwaysStoppedAnimation<Color>(mocha800),
          strokeCap: StrokeCap.round)),
      Text('${(ratio*100).toInt()}%', style: const TextStyle(
        fontSize: 13, fontWeight: FontWeight.bold, color: mocha800)),
    ]));
  }
}

class _WeekChart extends StatelessWidget {
  final Map<String, int> data;
  const _WeekChart(this.data);
  @override
  Widget build(BuildContext context) {
    final entries = data.entries.toList().reversed.take(8).toList().reversed.toList();
    final maxVal = entries.map((e) => e.value).fold(0, (a, b) => a > b ? a : b);
    return Column(children: [
      SizedBox(
        height: 100,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: entries.map((e) {
            final h = maxVal > 0 ? (e.value / maxVal) * 60.0 : 0.0;
            return SizedBox(
              width: 28,
              child: Column(mainAxisAlignment: MainAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
                Text('${e.value}', style: const TextStyle(fontSize: 10, color: midGray)),
                const SizedBox(height: 2),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  width: 24, height: h.clamp(2.0, 60.0),
                  decoration: BoxDecoration(
                    color: mocha800, borderRadius: BorderRadius.circular(6)),
                ),
              ]),
            );
          }).toList(),
        ),
      ),
      const SizedBox(height: 6),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: entries.map((e) => Text(e.key,
          style: const TextStyle(fontSize: 9, color: midGray))).toList(),
      ),
    ]);
  }
}

class _HistoryCard extends StatelessWidget {
  final WorkoutRecord record;
  const _HistoryCard(this.record);
  @override
  Widget build(BuildContext context) {
    final mins = record.durationSeconds ~/ 60;
    final d = record.date;
    return GlassCard(padding: const EdgeInsets.all(14), radius: 16, child: Row(children: [
      Container(width: 40, height: 40,
        decoration: BoxDecoration(color: terra100, borderRadius: BorderRadius.circular(12)),
        alignment: Alignment.center,
        child: const Text('💪', style: TextStyle(fontSize: 18))),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(record.sessionTitle, style: const TextStyle(fontSize: 14,
          fontWeight: FontWeight.w600, color: charcoal)),
        Text('${d.day}/${d.month}/${d.year} · ${mins}min',
          style: const TextStyle(fontSize: 11, color: midGray)),
        if (record.note != null && record.note!.isNotEmpty)
          Text('"${record.note}"', style: const TextStyle(
            fontSize: 11, color: midGray, fontStyle: FontStyle.italic)),
      ])),
    ]));
  }
}

class _WeekCard extends StatelessWidget {
  final int weekIndex;
  final ProgressStore store;
  const _WeekCard({required this.weekIndex, required this.store});
  @override
  Widget build(BuildContext context) {
    final ratio = store.weekRatio(weekIndex);
    final done = ratio >= 1.0;
    return GlassCard(radius: 18, padding: const EdgeInsets.all(14), child: Column(children: [
      Row(children: [
        Container(width: 40, height: 40,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: done
              ? [terra500, mocha800] : [blush200, blush300]),
            borderRadius: BorderRadius.circular(12)),
          alignment: Alignment.center,
          child: Text(done ? '✓' : '${weekIndex+1}', style: TextStyle(
            fontSize: 15, color: done ? warmWhite : (ratio > 0 ? mocha800 : midGray),
            fontWeight: FontWeight.w600))),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Semana ${weekIndex+1}', style: const TextStyle(
            fontSize: 14, fontWeight: FontWeight.w600, color: charcoal)),
          Text(_phaseLabel(weekIndex), style: const TextStyle(fontSize: 11, color: midGray)),
        ])),
        Row(children: List.generate(4, (d) => Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Container(width: 9, height: 9, decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: store.isDayChecked(weekIndex, d) ? mocha800 : lightGray))))),
      ]),
      const SizedBox(height: 10),
      Row(children: List.generate(4, (di) {
        final checked = store.isDayChecked(weekIndex, di);
        return Expanded(child: Padding(
          padding: EdgeInsets.only(right: di < 3 ? 8 : 0),
          child: GestureDetector(
            onTap: () => store.toggleDay(weekIndex, di),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: checked ? mocha800 : blush100,
                borderRadius: BorderRadius.circular(10)),
              alignment: Alignment.center,
              child: Column(children: [
                Text(checked ? '✓' : ['A','B','C','D'][di], style: TextStyle(
                  fontSize: 12, color: checked ? warmWhite : midGray,
                  fontWeight: checked ? FontWeight.bold : FontWeight.normal)),
                Text(checked ? 'Feito!' : 'Treino', style: TextStyle(
                  fontSize: 9, color: checked ? warmWhite.withOpacity(0.8) : midGray)),
              ]),
            ),
          ),
        ));
      })),
    ]));
  }
}

// ── Tab 2: Body weight ────────────────────────────────────────────────────────
class _WeightTab extends StatefulWidget {
  final AppStore app;
  const _WeightTab({required this.app});
  @override
  State<_WeightTab> createState() => _WeightTabState();
}

class _WeightTabState extends State<_WeightTab> {
  final _ctrl = TextEditingController();

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Future<void> _add() async {
    final kg = double.tryParse(_ctrl.text);
    if (kg == null) return;
    await widget.app.addWeightEntry(kg);
    _ctrl.clear();
    if (mounted) FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final log = widget.app.weightLog.reversed.toList();
    return ListView(padding: const EdgeInsets.all(20), children: [
      // Add entry
      GlassCard(padding: const EdgeInsets.all(18), child: Column(children: [
        const Text('Registar peso', style: TextStyle(fontSize: 15,
          fontWeight: FontWeight.w600, color: charcoal)),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: TextField(
            controller: _ctrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              hintText: 'Ex: 62.5',
              suffixText: 'kg',
              filled: true, fillColor: blush100,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
          )),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: _add,
            style: ElevatedButton.styleFrom(
              backgroundColor: mocha800, foregroundColor: warmWhite,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14)),
            child: const Text('Adicionar')),
        ]),
      ])),

      const SizedBox(height: 20),

      // Mini chart
      if (log.length >= 2) ...[
        const SectionLabel('EVOLUCAO'),
        const SizedBox(height: 10),
        GlassCard(padding: const EdgeInsets.all(16), child: _WeightChart(log.reversed.take(10).toList())),
        const SizedBox(height: 20),
      ],

      // Log list
      const SectionLabel('HISTORICO'),
      const SizedBox(height: 10),
      if (log.isEmpty)
        const Center(child: Padding(padding: EdgeInsets.all(20),
          child: Text('Ainda sem registos de peso.\nAdiciona o teu peso acima!',
            style: TextStyle(color: midGray), textAlign: TextAlign.center)))
      else
        ...log.take(20).map((e) {
          final d = e.date;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(color: warmWhite, borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                const Text('⚖️', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 12),
                Expanded(child: Text('${d.day}/${d.month}/${d.year}',
                  style: const TextStyle(fontSize: 14, color: charcoal))),
                Text('${e.kg} kg', style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold, color: mocha800)),
              ]),
            ),
          );
        }),
    ]);
  }
}

class _WeightChart extends StatelessWidget {
  final List<WeightEntry> entries;
  const _WeightChart(this.entries);
  @override
  Widget build(BuildContext context) {
    if (entries.length < 2) return const SizedBox.shrink();
    final weights = entries.map((e) => e.kg).toList();
    final minW = weights.reduce((a, b) => a < b ? a : b) - 1;
    final maxW = weights.reduce((a, b) => a > b ? a : b) + 1;
    final range = maxW - minW;
    return SizedBox(
      height: 80,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: entries.map((e) {
          final h = range > 0 ? ((e.kg - minW) / range) * 70.0 : 35.0;
          return Column(mainAxisAlignment: MainAxisAlignment.end, children: [
            Text('${e.kg}', style: const TextStyle(fontSize: 9, color: midGray)),
            const SizedBox(height: 2),
            Container(width: 20, height: h,
              decoration: BoxDecoration(
                color: terra500, borderRadius: BorderRadius.circular(5))),
          ]);
        }).toList(),
      ),
    );
  }
}

// ── Tab 3: Photos ─────────────────────────────────────────────────────────────
class _PhotosTab extends StatelessWidget {
  final ProgressStore progress;
  final ValueChanged<int> onTap;
  const _PhotosTab({required this.progress, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Fotografia-te todos os meses nas mesmas condições para acompanhar a evolução.',
        style: TextStyle(fontSize: 13, color: midGray, height: 1.5)),
      const SizedBox(height: 16),
      GridView.count(
        crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.75,
        children: List.generate(5, (m) {
          final path = progress.photoUris[m];
          return GestureDetector(
            onTap: () => onTap(m),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: path != null ? mocha100 : blush200,
                border: Border.all(color: path != null ? mocha400 : lightGray, width: 1.5)),
              child: path != null
                ? ClipRRect(borderRadius: BorderRadius.circular(17),
                    child: Image.file(File(path), fit: BoxFit.cover))
                : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Text('📷', style: TextStyle(fontSize: 32)),
                    const SizedBox(height: 8),
                    Text('Mes ${m+1}', style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600, color: charcoal)),
                    const SizedBox(height: 4),
                    const Text('Toca para adicionar',
                      style: TextStyle(fontSize: 11, color: midGray)),
                  ]),
            ),
          );
        }),
      ),
    ]);
  }
}

// ── Photo bottom sheet ────────────────────────────────────────────────────────
class _PhotoSheet extends StatelessWidget {
  final int monthIndex;
  final ProgressStore store;
  final VoidCallback onClose;
  const _PhotoSheet({required this.monthIndex, required this.store, required this.onClose});

  Future<void> _pick(BuildContext context) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) { await store.setPhoto(monthIndex, file.path); onClose(); }
  }

  @override
  Widget build(BuildContext context) {
    final path = store.photoUris[monthIndex];
    return GestureDetector(
      onTap: onClose,
      child: Container(
        color: mocha900.withOpacity(0.62),
        alignment: Alignment.bottomCenter,
        child: GestureDetector(
          onTap: () {},
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            decoration: const BoxDecoration(color: blush50,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(
                color: mocha400, borderRadius: BorderRadius.circular(50))),
              const SizedBox(height: 18),
              Text('Mes ${monthIndex+1}', style: const TextStyle(fontFamily: 'Georgia',
                fontSize: 18, fontWeight: FontWeight.bold, color: mocha800)),
              const SizedBox(height: 14),
              if (path != null)
                ClipRRect(borderRadius: BorderRadius.circular(20),
                  child: Image.file(File(path), height: 200, width: double.infinity, fit: BoxFit.cover))
              else
                Container(height: 100, width: double.infinity,
                  decoration: BoxDecoration(color: blush200, borderRadius: BorderRadius.circular(20)),
                  child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('📷', style: TextStyle(fontSize: 32)),
                    Text('Sem foto ainda', style: TextStyle(fontSize: 14, color: midGray)),
                  ])),
              const SizedBox(height: 20),
              PillButton(text: '📤  Carregar nova foto', onTap: () => _pick(context)),
              if (path != null) ...[
                const SizedBox(height: 10),
                PillButton(text: '🔍  Ver foto completa', bg: blush200, fg: mocha800,
                  onTap: () => showDialog(context: context,
                    builder: (_) => GestureDetector(onTap: () => Navigator.pop(context),
                      child: Container(color: mocha900,
                        child: Image.file(File(path), fit: BoxFit.contain))))),
              ],
              const SizedBox(height: 8),
              TextButton(onPressed: onClose, child: const Text('Cancelar',
                style: TextStyle(fontSize: 15, color: midGray))),
            ]),
          ),
        ),
      ),
    );
  }
}