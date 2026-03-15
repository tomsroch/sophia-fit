import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/progress_store.dart';
import '../data/app_store.dart';
import '../data/workout_data.dart';
import '../theme/colors.dart';
import '../theme/widgets.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onStartTrain;
  const HomeScreen({super.key, required this.onStartTrain});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressStore>();
    final app = context.watch<AppStore>();
    final ratio = (app.workoutHistory.length / 80.0).clamp(0.0, 1.0);
    final pColors = [mocha600, terra500, mocha800];

    return Scaffold(
      backgroundColor: blush50,
      body: CustomScrollView(slivers: [
        // Hero
        SliverToBoxAdapter(
          child: Container(
            decoration: BoxDecoration(gradient: headerGradient),
            padding: const EdgeInsets.fromLTRB(24, 64, 24, 44),
            child: Stack(children: [
              Positioned(right: -40, top: -20, child: Container(
                width: 200, height: 200,
                decoration: BoxDecoration(shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.04)),
              )),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                RichText(text: TextSpan(children: [
                  const TextSpan(text: 'Olá ', style: TextStyle(color: mocha200, fontSize: 20)),
                  TextSpan(text: 'Sophia', style: TextStyle(color: terra300, fontSize: 20, fontWeight: FontWeight.bold)),
                  const TextSpan(text: '! 🌸', style: TextStyle(color: mocha200, fontSize: 20)),
                ])),
                const SizedBox(height: 6),
                const Text('O teu plano\nde 5 meses', style: TextStyle(
                  fontFamily: 'Georgia', fontSize: 34, fontWeight: FontWeight.bold,
                  color: blush50, height: 1.2)),
                const SizedBox(height: 14),
                // Streak badge
                if (app.streak > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: terra500.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(50),
                      border: Border.all(color: terra300.withOpacity(0.5)),
                    ),
                    child: Text('🔥 ${app.streak} dias seguidos!',
                      style: const TextStyle(color: warmWhite, fontSize: 13, fontWeight: FontWeight.w600)),
                  ),
                const SizedBox(height: 14),
                Wrap(spacing: 8, children: const [
                  GlassPill('Iniciante'), GlassPill('Halteres'), GlassPill('30–40 min'),
                ]),
                const SizedBox(height: 22),
                GestureDetector(
                  onTap: onStartTrain,
                  child: Container(
                    height: 52, width: double.infinity,
                    decoration: BoxDecoration(color: warmWhite, borderRadius: BorderRadius.circular(16)),
                    alignment: Alignment.center,
                    child: const Text('▶  Iniciar treino', style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold, color: mocha900)),
                  ),
                ),
              ]),
            ]),
          ),
        ),

        // Stats strip
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          sliver: SliverToBoxAdapter(
            child: Row(children: [
              Expanded(child: _StatBox('${progress.totalChecked}', 'treinos', terra500)),
              const SizedBox(width: 10),
              Expanded(child: _StatBox('${app.streak}', 'dias seguidos', mocha600)),
              const SizedBox(width: 10),
              Expanded(child: _StatBox('${app.workoutHistory.length}', 'sessoes', mocha400)),
            ]),
          ),
        ),

        // Progress bar
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          sliver: SliverToBoxAdapter(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Progresso geral', style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w600, color: charcoal)),
                Text('${(ratio * 100).toInt()}%', style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.bold, color: mocha800)),
              ]),
              const SizedBox(height: 10),
              ClipRRect(borderRadius: BorderRadius.circular(50),
                child: LinearProgressIndicator(value: ratio, minHeight: 10,
                  backgroundColor: lightGray,
                  valueColor: const AlwaysStoppedAnimation<Color>(mocha800))),
            ],
          )),
        ),

        // ── Treino de hoje ────────────────────────────────────────────────────
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          sliver: SliverToBoxAdapter(
            child: _TodayCard(store: progress, onStartTrain: onStartTrain),
          ),
        ),

        // Tomas quote
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          sliver: SliverToBoxAdapter(child: _TomasQuoteCard()),
        ),

        // Recent workout
        if (app.workoutHistory.isNotEmpty) ...[
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 8),
            sliver: SliverToBoxAdapter(child: SectionLabel('ULTIMO TREINO')),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(child: _LastWorkoutCard(app.workoutHistory.first)),
          ),
        ],

        // Next sessions
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(20, 24, 20, 8),
          sliver: SliverToBoxAdapter(child: SectionLabel('PROXIMOS TREINOS')),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(delegate: SliverChildBuilderDelegate((ctx, i) {
            final sessions = phases.expand((p) => p.sessions).take(3).toList();
            final s = sessions[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _NTCCard(emoji: s.emoji, title: s.title,
                sub: '${s.exercises.length} exercicios · 30–40 min',
                accent: pColors[i % pColors.length], onTap: onStartTrain),
            );
          }, childCount: 3)),
        ),

        // Phase overview
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
          sliver: SliverToBoxAdapter(child: SectionLabel('FASES DO PLANO')),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          sliver: SliverList(delegate: SliverChildBuilderDelegate((ctx, i) {
            final phase = phases[i];
            final accent = pColors[i % pColors.length];
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(children: [
                  Container(width: 40, height: 40,
                    decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(13)),
                    alignment: Alignment.center,
                    child: Text('${phase.number}', style: const TextStyle(
                      color: warmWhite, fontSize: 17, fontWeight: FontWeight.bold))),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(phase.title, style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600, color: charcoal)),
                    Text(phase.months, style: const TextStyle(fontSize: 12, color: midGray)),
                  ])),
                  Text('${phase.sessions.length} sessoes',
                    style: const TextStyle(fontSize: 12, color: midGray)),
                ]),
              ),
              if (i < phases.length - 1) const Divider(color: lightGray, height: 1, thickness: 0.5),
            ]);
          }, childCount: phases.length)),
        ),
      ]),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String value, label;
  final Color color;
  const _StatBox(this.value, this.label, this.color);
  @override
  Widget build(BuildContext context) {
    return GlassCard(padding: const EdgeInsets.all(14), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: TextStyle(fontFamily: 'Georgia', fontSize: 22,
          fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 11, color: midGray)),
      ],
    ));
  }
}

class _TodayCard extends StatelessWidget {
  final ProgressStore store;
  final VoidCallback onStartTrain;
  const _TodayCard({required this.store, required this.onStartTrain});

  static const _dayNames = ['', 'Segunda', 'Terça', 'Quarta', 'Quinta', 'Sexta', 'Sábado', 'Domingo'];
  static const _trainDayLetters = ['A', 'B', 'C', 'D'];

  Future<void> _pickStartDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: store.startDate ?? DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      helpText: 'Quando começaste o plano?',
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: mocha800, onPrimary: warmWhite)),
        child: child!),
    );
    if (picked != null) await store.setStartDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    final today = store.todaySession;
    final isRest = store.isTodayRestDay;
    final weekday = _dayNames[DateTime.now().weekday];
    final hasStartDate = store.startDate != null;

    // Resto day
    if (isRest) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: blush100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: lightGray)),
        child: Row(children: [
          const Text('🌿', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$weekday — Dia de descanso',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: charcoal)),
            const SizedBox(height: 3),
            const Text('Recupera bem. O próximo treino é amanhã.',
              style: TextStyle(fontSize: 12, color: midGray)),
          ])),
        ]),
      );
    }

    // No start date set yet
    if (!hasStartDate) {
      return GestureDetector(
        onTap: () => _pickStartDate(context),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [mocha800, mocha700]),
            borderRadius: BorderRadius.circular(20)),
          child: Row(children: [
            const Text('📅', style: TextStyle(fontSize: 28)),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Quando começaste?', style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.w600, color: warmWhite)),
              const SizedBox(height: 3),
              const Text('Toca para definir a data de início do plano.',
                style: TextStyle(fontSize: 12, color: mocha200)),
            ])),
            const Icon(Icons.arrow_forward_ios, color: mocha200, size: 14),
          ]),
        ),
      );
    }

    // Today has a session
    final phase = phases[today!.phaseIndex];
    final session = phase.sessions[today.sessionIndex];
    final accent = phaseColors[today.phaseIndex % phaseColors.length];
    final letter = _trainDayLetters[today.trainDayIndex];

    return GestureDetector(
      onTap: onStartTrain,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: mocha900,
          borderRadius: BorderRadius.circular(20)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: accent, borderRadius: BorderRadius.circular(50)),
              child: Text('$weekday · Treino $letter',
                style: const TextStyle(fontSize: 11, color: warmWhite,
                  fontWeight: FontWeight.w600, letterSpacing: 0.5)),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(50)),
              child: Text('Fase ${phase.number}',
                style: const TextStyle(fontSize: 11, color: mocha200)),
            ),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Text(session.emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(session.title, style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: warmWhite,
                fontFamily: 'Georgia')),
              const SizedBox(height: 3),
              Text('${session.exercises.length} exercícios · ~35 min',
                style: const TextStyle(fontSize: 12, color: mocha200)),
            ])),
          ]),
          const SizedBox(height: 16),
          Container(
            width: double.infinity, height: 46,
            decoration: BoxDecoration(
              color: accent, borderRadius: BorderRadius.circular(12)),
            alignment: Alignment.center,
            child: const Text('▶  Iniciar treino hoje',
              style: TextStyle(color: warmWhite, fontSize: 14, fontWeight: FontWeight.bold)),
          ),
        ]),
      ),
    );
  }
}

class _TomasQuoteCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final idx = DateTime.now().day % tomasQuotes.length;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [mocha800.withOpacity(0.9), terra600.withOpacity(0.8)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('💛', style: TextStyle(fontSize: 22)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Do Tomás', style: TextStyle(fontSize: 11, color: Colors.white70,
            fontWeight: FontWeight.w600, letterSpacing: 1)),
          const SizedBox(height: 4),
          Text(tomasQuotes[idx], style: const TextStyle(
            fontSize: 14, color: warmWhite, height: 1.4, fontStyle: FontStyle.italic)),
        ])),
      ]),
    );
  }
}

class _LastWorkoutCard extends StatelessWidget {
  final WorkoutRecord record;
  const _LastWorkoutCard(this.record);
  @override
  Widget build(BuildContext context) {
    final mins = record.durationSeconds ~/ 60;
    final dateStr = '${record.date.day}/${record.date.month}/${record.date.year}';
    return GlassCard(padding: const EdgeInsets.all(16), radius: 18, child: Row(children: [
      Container(width: 44, height: 44,
        decoration: BoxDecoration(color: mocha100, borderRadius: BorderRadius.circular(14)),
        alignment: Alignment.center,
        child: const Text('✓', style: TextStyle(fontSize: 20, color: mocha800, fontWeight: FontWeight.bold))),
      const SizedBox(width: 14),
      Flexible(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(record.sessionTitle, style: const TextStyle(
          fontSize: 15, fontWeight: FontWeight.w600, color: charcoal)),
        Text('$dateStr · ${mins}min', style: const TextStyle(fontSize: 12, color: midGray)),
        if (record.note != null && record.note!.isNotEmpty)
          Text('"${record.note}"', style: const TextStyle(
            fontSize: 12, color: midGray, fontStyle: FontStyle.italic)),
      ])),
    ]));
  }
}

class _NTCCard extends StatelessWidget {
  final String emoji, title, sub;
  final Color accent;
  final VoidCallback onTap;
  const _NTCCard({required this.emoji, required this.title, required this.sub,
    required this.accent, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(color: warmWhite, borderRadius: BorderRadius.circular(18),
          border: Border.all(color: lightGray)),
        child: Row(children: [
          Container(width: 5, height: 70,
            decoration: BoxDecoration(color: accent,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18), bottomLeft: Radius.circular(18)))),
          const SizedBox(width: 14),
          Container(width: 46, height: 46,
            decoration: BoxDecoration(color: accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14)),
            alignment: Alignment.center,
            child: Text(emoji, style: const TextStyle(fontSize: 22))),
          const SizedBox(width: 12),
          Flexible(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min, children: [
              Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: charcoal)),
              Text(sub, style: const TextStyle(fontSize: 12, color: midGray)),
            ])),
          const SizedBox(width: 12),
          const Text('›', style: TextStyle(fontSize: 20, color: midGray)),
          const SizedBox(width: 14),
        ]),
      ),
    );
  }
}