import 'package:flutter/material.dart';
import '../data/workout_data.dart';
import '../theme/colors.dart';
import '../theme/widgets.dart';

class DayScreen extends StatelessWidget {
  final int phaseIndex, sessionIndex;
  const DayScreen({super.key, required this.phaseIndex, required this.sessionIndex});

  @override
  Widget build(BuildContext context) {
    final phase = phases[phaseIndex];
    final session = phase.sessions[sessionIndex];
    final accent = phaseColors[phaseIndex % phaseColors.length];

    return Scaffold(
      backgroundColor: blush50,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [accent, mocha900],
                ),
              ),
              padding: const EdgeInsets.fromLTRB(22, 60, 22, 30),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                TextButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_ios, size: 16, color: Colors.white70),
                  label: const Text('Voltar', style: TextStyle(color: Colors.white70)),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                ),
                const SizedBox(height: 8),
                Text('${session.emoji}  ${session.title}',
                  style: const TextStyle(fontFamily: 'Georgia', fontSize: 26, fontWeight: FontWeight.bold, color: warmWhite)),
                if (session.subtitle.isNotEmpty)
                  Text(session.subtitle, style: const TextStyle(fontSize: 15, color: Colors.white70)),
                const SizedBox(height: 14),
                Wrap(spacing: 8, children: [
                  GlassPill('Fase ${phase.number}'),
                  GlassPill('${session.exercises.length} exercicios'),
                  const GlassPill('30–40 min'),
                ]),
              ]),
            ),
          ),

          _SectionHeader('🔥', 'Aquecimento', '5–7 minutos'),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(delegate: SliverChildBuilderDelegate(
              (ctx, i) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _SimpleCard(i + 1, session.warmup[i].name,
                  session.warmup[i].duration, session.warmup[i].notes, terra300),
              ),
              childCount: session.warmup.length,
            )),
          ),

          _SectionHeader('💪', 'Treino Principal', '${session.exercises.length} exercicios'),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(delegate: SliverChildBuilderDelegate(
              (ctx, i) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ExerciseCard(i + 1, session.exercises[i], accent),
              ),
              childCount: session.exercises.length,
            )),
          ),

          _SectionHeader('🧘', 'Retorno à Calma', '5 minutos'),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            sliver: SliverList(delegate: SliverChildBuilderDelegate(
              (ctx, i) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _SimpleCard(i + 1, session.cooldown[i].name,
                  session.cooldown[i].duration, session.cooldown[i].notes, mocha400),
              ),
              childCount: session.cooldown.length,
            )),
          ),
        ],
      ),
    );
  }
}

SliverToBoxAdapter _SectionHeader(String emoji, String title, String sub) {
  return SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Row(children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: charcoal)),
          Text(sub, style: const TextStyle(fontSize: 12, color: midGray)),
        ]),
      ]),
    ),
  );
}

class _SimpleCard extends StatelessWidget {
  final int number;
  final String name, detail, notes;
  final Color accent;
  const _SimpleCard(this.number, this.name, this.detail, this.notes, this.accent);

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 18,
      padding: const EdgeInsets.all(14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(color: accent.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
          alignment: Alignment.center,
          child: Text('$number', style: TextStyle(fontSize: 13, color: accent, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: charcoal)),
          const SizedBox(height: 2),
          Text(detail, style: TextStyle(fontSize: 12, color: accent, fontWeight: FontWeight.w500)),
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(notes, style: const TextStyle(fontSize: 12, color: midGray)),
          ],
        ])),
      ]),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  final int number;
  final Exercise exercise;
  final Color accent;
  const _ExerciseCard(this.number, this.exercise, this.accent);

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 22,
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(12)),
            alignment: Alignment.center,
            child: Text('$number', style: const TextStyle(fontSize: 15, color: warmWhite, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(exercise.name,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: charcoal))),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          _Stat('Series', exercise.sets, accent),
          const SizedBox(width: 8),
          Expanded(child: _Stat('Reps / Tempo', exercise.repsOrTime, accent)),
          const SizedBox(width: 8),
          _Stat('Descanso', exercise.rest, accent),
        ]),
        if (exercise.notes.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accent.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('📌  ', style: TextStyle(fontSize: 12)),
              Expanded(child: Text(exercise.notes, style: const TextStyle(fontSize: 12, color: charcoal))),
            ]),
          ),
        ],
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _Stat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(children: [
        Text(value, style: TextStyle(fontSize: 14, color: color, fontWeight: FontWeight.w600)),
        Text(label, style: const TextStyle(fontSize: 10, color: midGray)),
      ]),
    );
  }
}
