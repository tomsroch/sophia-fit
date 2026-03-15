import 'package:flutter/material.dart';
import '../data/workout_data.dart';
import '../theme/colors.dart';
import '../theme/widgets.dart';
import 'day_screen.dart';

class WorkoutsScreen extends StatelessWidget {
  const WorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: blush50,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(gradient: headerGradient),
              padding: const EdgeInsets.fromLTRB(24, 64, 24, 36),
              child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Plano de treino', style: TextStyle(fontSize: 11, color: mocha200, letterSpacing: 1.5)),
                SizedBox(height: 4),
                Text('Sessões', style: TextStyle(fontFamily: 'Georgia', fontSize: 26,
                  fontWeight: FontWeight.bold, color: blush50)),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((ctx, i) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _PhaseBlock(phaseIndex: i),
                );
              }, childCount: phases.length),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhaseBlock extends StatefulWidget {
  final int phaseIndex;
  const _PhaseBlock({required this.phaseIndex});

  @override
  State<_PhaseBlock> createState() => _PhaseBlockState();
}

class _PhaseBlockState extends State<_PhaseBlock> {
  late bool _open;

  @override
  void initState() {
    super.initState();
    _open = widget.phaseIndex == 0;
  }

  @override
  Widget build(BuildContext context) {
    final phase = phases[widget.phaseIndex];
    final accent = phaseColors[widget.phaseIndex % phaseColors.length];

    return GlassCard(
      radius: 22,
      child: Column(children: [
        InkWell(
          onTap: () => setState(() => _open = !_open),
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(children: [
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [accent, mocha900]),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text('${phase.number}', style: const TextStyle(fontFamily: 'Georgia', fontSize: 22,
                  color: warmWhite, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(phase.months, style: const TextStyle(fontSize: 12, color: midGray)),
                Text(phase.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: charcoal)),
              ])),
              Text(_open ? '▲' : '▼', style: const TextStyle(fontSize: 12, color: midGray)),
            ]),
          ),
        ),
        if (_open) ...[
          const Divider(color: lightGray, height: 1, thickness: 0.5, indent: 18, endIndent: 18),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
            child: Text(phase.objective, style: const TextStyle(fontSize: 13, color: midGray, height: 1.5)),
          ),
          ...List.generate(phase.sessions.length, (si) => _SessionRow(
            session: phase.sessions[si],
            accent: accent,
            isLast: si == phase.sessions.length - 1,
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => DayScreen(phaseIndex: widget.phaseIndex, sessionIndex: si),
            )),
          )),
          const SizedBox(height: 8),
        ],
      ]),
    );
  }
}

class _SessionRow extends StatelessWidget {
  final Session session;
  final Color accent;
  final bool isLast;
  final VoidCallback onTap;
  const _SessionRow({required this.session, required this.accent, required this.isLast, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          child: Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: accent.withOpacity(0.12), borderRadius: BorderRadius.circular(15)),
              alignment: Alignment.center,
              child: Text(session.emoji, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(session.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: charcoal)),
              if (session.subtitle.isNotEmpty)
                Text(session.subtitle, style: const TextStyle(fontSize: 12, color: midGray)),
            ])),
            Text('${session.exercises.length} exerc.', style: const TextStyle(fontSize: 12, color: midGray)),
            const SizedBox(width: 6),
            const Text('›', style: TextStyle(fontSize: 20, color: midGray)),
          ]),
        ),
      ),
      if (!isLast) const Divider(color: lightGray, height: 1, thickness: 0.5, indent: 18, endIndent: 18),
    ]);
  }
}
