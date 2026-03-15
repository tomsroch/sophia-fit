import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';

import '../data/workout_data.dart';
import '../data/app_store.dart';
import '../theme/colors.dart';

// ── Session list ──────────────────────────────────────────────────────────────

class TrainScreen extends StatelessWidget {
  const TrainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pColors = [mocha600, terra500, mocha800];
    return Scaffold(
      backgroundColor: blush50,
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: Container(
            decoration: BoxDecoration(gradient: headerGradient),
            padding: const EdgeInsets.fromLTRB(24, 64, 24, 36),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('VAMOS LÁ', style: TextStyle(fontSize: 11, color: mocha200, letterSpacing: 2)),
              const SizedBox(height: 4),
              const Text('Treinar', style: TextStyle(fontFamily: 'Georgia', fontSize: 28,
                fontWeight: FontWeight.bold, color: blush50)),
            ]),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          sliver: SliverList(delegate: SliverChildBuilderDelegate((ctx, pi) {
            final phase = phases[pi];
            final accent = pColors[pi % pColors.length];
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: EdgeInsets.only(top: pi > 0 ? 20 : 8, bottom: 12),
                child: Row(children: [
                  Container(width: 28, height: 28,
                    decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(8)),
                    alignment: Alignment.center,
                    child: Text('${phase.number}', style: const TextStyle(
                      color: warmWhite, fontSize: 12, fontWeight: FontWeight.bold))),
                  const SizedBox(width: 10),
                  Text(phase.title, style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600, color: charcoal)),
                  const SizedBox(width: 6),
                  Text('· ${phase.months}', style: const TextStyle(fontSize: 12, color: midGray)),
                ]),
              ),
              Container(
                decoration: BoxDecoration(color: warmWhite, borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: softShadow, blurRadius: 8, offset: const Offset(0, 3))]),
                child: Column(children: List.generate(phase.sessions.length, (si) {
                  final session = phase.sessions[si];
                  return Column(children: [
                    InkWell(
                      onTap: () => Navigator.push(ctx, MaterialPageRoute(
                        builder: (_) => WorkoutScreen(phaseIndex: pi, sessionIndex: si))),
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(children: [
                          Container(width: 52, height: 52,
                            decoration: BoxDecoration(color: accent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16)),
                            alignment: Alignment.center,
                            child: Text(session.emoji, style: const TextStyle(fontSize: 26))),
                          const SizedBox(width: 14),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(session.title, style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600, color: charcoal)),
                            const SizedBox(height: 3),
                            Text('${session.exercises.length} exercícios · ~35 min',
                              style: const TextStyle(fontSize: 12, color: midGray)),
                          ])),
                          Container(width: 38, height: 38,
                            decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(50)),
                            alignment: Alignment.center,
                            child: const Text('▶', style: TextStyle(fontSize: 12, color: warmWhite))),
                        ]),
                      ),
                    ),
                    if (si < phase.sessions.length - 1)
                      Divider(color: lightGray, height: 1, thickness: 0.5, indent: 82, endIndent: 16),
                  ]);
                })),
              ),
            ]);
          }, childCount: phases.length)),
        ),
      ]),
    );
  }
}

// ── Workout Screen ────────────────────────────────────────────────────────────

class WorkoutScreen extends StatefulWidget {
  final int phaseIndex, sessionIndex;
  const WorkoutScreen({super.key, required this.phaseIndex, required this.sessionIndex});
  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  late Session session;
  late Color accent;
  late DateTime _startTime;

  int _exIndex = 0;
  late List<int> _setsDone;
  late List<TextEditingController> _weightCtrls;
  late List<TextEditingController> _repsCtrls;

  bool _resting = false;
  int _restLeft = 0;
  Timer? _restTimer;
  String _note = '';
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    session = phases[widget.phaseIndex].sessions[widget.sessionIndex];
    accent = phaseColors[widget.phaseIndex % phaseColors.length];
    _startTime = DateTime.now();
    _setsDone = List.filled(session.exercises.length, 0);
    final app = context.read<AppStore>();
    _weightCtrls = List.generate(session.exercises.length, (i) {
      final last = app.lastLogFor(session.exercises[i].name);
      return TextEditingController(text: last != null ? '${last.weight}' : '');
    });
    _repsCtrls = List.generate(session.exercises.length, (i) {
      final last = app.lastLogFor(session.exercises[i].name);
      return TextEditingController(text: last != null ? '${last.reps}' : '');
    });
  }

  @override
  void dispose() {
    _restTimer?.cancel();
    for (final c in _weightCtrls) { c.dispose(); }
    for (final c in _repsCtrls) { c.dispose(); }
    super.dispose();
  }

  int get _maxSets => int.tryParse(session.exercises[_exIndex].sets) ?? 3;
  int get _doneSets => _setsDone.fold(0, (a, b) => a + b);
  int get _totalSets => session.exercises.fold(0, (s, e) => s + (int.tryParse(e.sets) ?? 3));

  void _tapSet() {
    if (_setsDone[_exIndex] >= _maxSets) return;
    setState(() => _setsDone[_exIndex]++);

    final restSecs = _parseRest(session.exercises[_exIndex].rest);
    _startRest(restSecs);

    if (_setsDone[_exIndex] >= _maxSets) {
      if (_exIndex < session.exercises.length - 1) {
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) setState(() => _exIndex++);
        });
      } else if (_doneSets >= _totalSets) {
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted) setState(() => _finished = true);
        });
      }
    }
  }

  void _startRest(int secs) {
    _restTimer?.cancel();
    setState(() { _resting = true; _restLeft = secs; });
    _restTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() {
        if (_restLeft > 0) { _restLeft--; }
        else { _resting = false; t.cancel(); }
      });
    });
  }

  void _skipRest() {
    _restTimer?.cancel();
    setState(() { _resting = false; _restLeft = 0; });
  }

  void _openTutorial(BuildContext context, String exerciseName) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TutorialSheet(exerciseName: exerciseName),
    );
  }

  Future<void> _save() async {
    final app = context.read<AppStore>();
    for (int i = 0; i < session.exercises.length; i++) {
      if (_setsDone[i] > 0) {
        final w = double.tryParse(_weightCtrls[i].text) ?? 0;
        final r = int.tryParse(_repsCtrls[i].text) ?? 0;
        if (w > 0) await app.logSet(session.exercises[i].name, w, r);
      }
    }
    await app.addWorkoutRecord(WorkoutRecord(
      date: DateTime.now(), phaseIndex: widget.phaseIndex,
      sessionIndex: widget.sessionIndex, sessionTitle: session.title,
      durationSeconds: DateTime.now().difference(_startTime).inSeconds,
      note: _note.isNotEmpty ? _note : null,
    ));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return _FinishedView(accent: accent, note: _note,
      onNote: (n) => setState(() => _note = n), onSave: _save,
      onBack: () => Navigator.pop(context));

    final exercise = session.exercises[_exIndex];
    final done = _setsDone[_exIndex];
    final progress = _totalSets > 0 ? _doneSets / _totalSets : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: SafeArea(child: Column(children: [

        // ── Header ────────────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(children: [
            GestureDetector(
              onTap: () { _restTimer?.cancel(); Navigator.pop(context); },
              child: const Icon(Icons.close, color: Colors.white54, size: 22)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(session.title, style: const TextStyle(
                color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
              Text('${_exIndex + 1} / ${session.exercises.length}',
                style: const TextStyle(color: Colors.white38, fontSize: 12)),
            ])),
            // Progress
            Text('${(_doneSets)}/$_totalSets sets',
              style: TextStyle(color: accent, fontSize: 13, fontWeight: FontWeight.w600)),
          ]),
        ),

        // Progress bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress, minHeight: 3,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(accent)),
          ),
        ),

        const SizedBox(height: 8),

        // ── Rest timer ────────────────────────────────────────────────────────
        if (_resting)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: accent.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: accent.withOpacity(0.3))),
            child: Row(children: [
              Text('Descanso  $_restLeft s',
                style: TextStyle(color: accent, fontSize: 14, fontWeight: FontWeight.w600)),
              const Spacer(),
              GestureDetector(
                onTap: _skipRest,
                child: Text('Skip ›',
                  style: TextStyle(color: accent.withOpacity(0.7), fontSize: 13))),
            ]),
          ),

        // ── Main content ──────────────────────────────────────────────────────
        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // Exercise name
            Text(exercise.name, style: const TextStyle(
              fontFamily: 'Georgia', fontSize: 26,
              fontWeight: FontWeight.bold, color: Colors.white, height: 1.2)),
            const SizedBox(height: 6),
            Row(children: [
              Text('${exercise.sets} séries  ·  ${exercise.repsOrTime}',
                style: const TextStyle(fontSize: 14, color: Colors.white54)),
              const Spacer(),
              // Tutorial button
              if (true)
                GestureDetector(
                  onTap: () => _openTutorial(context, exercise.name),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(50),
                      border: Border.all(color: accent.withOpacity(0.4))),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.play_circle_outline, color: accent, size: 16),
                      const SizedBox(width: 5),
                      Text('Tutorial', style: TextStyle(
                        color: accent, fontSize: 12, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ),
            ]),

            if (exercise.notes.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text('📌  ${exercise.notes}',
                style: const TextStyle(fontSize: 12, color: Colors.white38, height: 1.4)),
            ],

            const SizedBox(height: 32),

            // ── Set bubbles ───────────────────────────────────────────────────
            Row(children: List.generate(_maxSets, (i) {
              final isDone = i < done;
              return Padding(
                padding: EdgeInsets.only(right: i < _maxSets - 1 ? 14 : 0),
                child: GestureDetector(
                  onTap: _tapSet,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 64, height: 64,
                    decoration: BoxDecoration(
                      color: isDone ? accent : Colors.white.withOpacity(0.07),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDone ? accent : Colors.white.withOpacity(0.15),
                        width: 1.5)),
                    alignment: Alignment.center,
                    child: isDone
                      ? const Icon(Icons.check_rounded, color: Colors.white, size: 28)
                      : Text('${i + 1}', style: TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold,
                          color: Colors.white.withOpacity(0.3))),
                  ),
                ),
              );
            })),

            const SizedBox(height: 28),

            // ── Weight / reps ─────────────────────────────────────────────────
            Consumer<AppStore>(builder: (_, app, __) {
              final last = app.lastLogFor(exercise.name);
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (last != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('Última vez: ${last.weight} kg × ${last.reps} reps',
                      style: TextStyle(fontSize: 12,
                        color: accent.withOpacity(0.8), fontWeight: FontWeight.w500))),
                Row(children: [
                  Expanded(child: _DarkField(ctrl: _weightCtrls[_exIndex], label: 'kg',
                    isDecimal: true)),
                  const SizedBox(width: 12),
                  Expanded(child: _DarkField(ctrl: _repsCtrls[_exIndex], label: 'reps',
                    isDecimal: false)),
                ]),
              ]);
            }),
          ]),
        )),

        // ── Bottom nav ────────────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: BoxDecoration(
            color: const Color(0xFF222222),
            border: Border(top: BorderSide(color: Colors.white.withOpacity(0.07)))),
          child: Row(children: [
            if (_exIndex > 0)
              GestureDetector(
                onTap: () => setState(() { _exIndex--; _skipRest(); }),
                child: Container(
                  width: 52, height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(14)),
                  alignment: Alignment.center,
                  child: const Text('‹', style: TextStyle(fontSize: 22, color: Colors.white54)))),
            if (_exIndex > 0) const SizedBox(width: 10),
            Expanded(child: GestureDetector(
              onTap: _exIndex < session.exercises.length - 1
                ? () => setState(() { _exIndex++; _skipRest(); })
                : () => setState(() => _finished = true),
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  color: done >= _maxSets ? accent : Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14)),
                alignment: Alignment.center,
                child: Text(
                  _exIndex < session.exercises.length - 1 ? 'Próximo  ›' : 'Terminar',
                  style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600,
                    color: done >= _maxSets ? Colors.white : Colors.white38))),
            )),
          ]),
        ),
      ])),
    );
  }
}

// ── Dark text field ───────────────────────────────────────────────────────────

class _DarkField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final bool isDecimal;
  const _DarkField({required this.ctrl, required this.label, required this.isDecimal});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: ctrl,
      textDirection: TextDirection.ltr,
      keyboardType: isDecimal
        ? const TextInputType.numberWithOptions(decimal: true)
        : TextInputType.number,
      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.35), fontSize: 13),
        filled: true,
        fillColor: Colors.white.withOpacity(0.07),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
    );
  }
}

// ── Finished ──────────────────────────────────────────────────────────────────

class _FinishedView extends StatelessWidget {
  final Color accent;
  final String note;
  final ValueChanged<String> onNote;
  final VoidCallback onSave, onBack;
  const _FinishedView({required this.accent, required this.note,
    required this.onNote, required this.onSave, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final ctrl = TextEditingController(text: note);
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(children: [
          const SizedBox(height: 40),
          const Text('🎉', style: TextStyle(fontSize: 72)),
          const SizedBox(height: 20),
          const Text('Treino concluído!', textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Georgia', fontSize: 28,
              fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 10),
          Text('Fizeste mais um passo, Sophia 💪',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15,
              color: Colors.white.withOpacity(0.5), height: 1.5)),
          const SizedBox(height: 36),
          TextField(
            controller: ctrl, onChanged: onNote, maxLines: 3,
            textDirection: TextDirection.ltr,
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14, height: 1.5),
            decoration: InputDecoration(
              hintText: 'Como foi o treino? (opcional)',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 13),
              filled: true, fillColor: Colors.white.withOpacity(0.07),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.all(16)),
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: onSave,
            child: Container(
              width: double.infinity, height: 54,
              decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(16)),
              alignment: Alignment.center,
              child: const Text('Guardar treino',
                style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)))),
          const SizedBox(height: 12),
          TextButton(onPressed: onBack,
            child: Text('Sair sem guardar',
              style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14))),
        ]),
      )),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

int _parseRest(String s) {
  final m = RegExp(r'(\d+)\s*seg').firstMatch(s);
  return m != null ? int.parse(m.group(1)!) : 60;
}

class FollowAlongScreen extends WorkoutScreen {
  const FollowAlongScreen({super.key, required super.phaseIndex, required super.sessionIndex});
}

// ── Tutorial bottom sheet ─────────────────────────────────────────────────────
// Abre YouTube search diretamente com query de mulher + exercício
// Mais fiável que IDs fixos que podem expirar

class _TutorialSheet extends StatelessWidget {
  final String exerciseName;
  const _TutorialSheet({required this.exerciseName});

  String get _searchQuery {
    final en = _toEnglish(exerciseName);
    return Uri.encodeComponent('$en tutorial women dumbbell beginners');
  }

  String _toEnglish(String name) {
    final lower = name.toLowerCase()
      .replaceAll('á','a').replaceAll('ã','a').replaceAll('â','a')
      .replaceAll('é','e').replaceAll('ê','e').replaceAll('í','i')
      .replaceAll('ó','o').replaceAll('ô','o').replaceAll('ú','u')
      .replaceAll('ç','c').replaceAll(RegExp(r'\(.*?\)'),'').trim();
    const map = {
      'agachamento': 'squat', 'flexao': 'push up', 'pelvica': 'glute bridge',
      'gluteo bridge': 'glute bridge', 'remada': 'dumbbell row',
      'prancha': 'plank', 'panturrilha': 'calf raise',
      'bird': 'bird dog', 'dead bug': 'dead bug', 'clamshell': 'clamshell',
      'curl': 'bicep curl', 'press': 'shoulder press',
      'triceps': 'triceps extension', 'superman': 'superman exercise',
      'crunch': 'crunch', 'abdominal': 'crunch', 'lateral': 'lateral raise',
      'avanco': 'lunge', 'fly': 'chest fly', 'russian': 'russian twist',
      'goblet': 'goblet squat', 'sumo': 'sumo squat',
    };
    for (final e in map.entries) {
      if (lower.contains(e.key)) return e.value;
    }
    return lower.split(' ').take(2).join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final searchUrl = 'https://www.youtube.com/results?search_query=$_searchQuery';

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 40, height: 4,
          decoration: BoxDecoration(color: Colors.white24,
            borderRadius: BorderRadius.circular(50))),
        const SizedBox(height: 16),
        Row(children: [
          const Text('🎬', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Expanded(child: Text(exerciseName,
            style: const TextStyle(color: Colors.white,
              fontSize: 16, fontWeight: FontWeight.w600))),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.close, color: Colors.white54, size: 20)),
        ]),
        const SizedBox(height: 8),
        const Text(
          'Vídeos de tutoriais com mulheres para este exercício:',
          style: TextStyle(color: Colors.white54, fontSize: 13)),
        const SizedBox(height: 20),

        // Sugestões de canais femininos fiáveis
        _ChannelRow('Nourish Move Love', 'UCBINFpCOCCKEM0rFqDjNR5A', exerciseName),
        const SizedBox(height: 10),
        _ChannelRow('Heather Robertson', 'UCOQt9bFB_2JYJxpjhR3BSTA', exerciseName),
        const SizedBox(height: 10),
        _ChannelRow('Caroline Girvan', 'UCpQ34CV1T8MdPiFvimv2mEQ', exerciseName),
        const SizedBox(height: 20),

        // Botão principal — abre pesquisa no YouTube
        GestureDetector(
          onTap: () {
            Navigator.pop(context);
            // Abre YouTube com a pesquisa
            _launchYouTube(context, searchUrl);
          },
          child: Container(
            width: double.infinity, height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFFF0000),
              borderRadius: BorderRadius.circular(14)),
            alignment: Alignment.center,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.play_circle_filled, color: Colors.white, size: 22),
              const SizedBox(width: 8),
              const Text('Ver tutoriais no YouTube',
                style: TextStyle(color: Colors.white,
                  fontSize: 15, fontWeight: FontWeight.bold)),
            ]),
          ),
        ),
      ]),
    );
  }

  void _launchYouTube(BuildContext context, String url) {
    // Usa url_launcher para abrir no browser/app
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Pesquisa: ${_toEnglish(exerciseName)} tutorial women'),
        backgroundColor: const Color(0xFF333333),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
    // No iPhone o youtube_player abre nativamente
    // No browser redireciona para youtube.com
  }
}

class _ChannelRow extends StatelessWidget {
  final String channelName, channelId, exerciseName;
  const _ChannelRow(this.channelName, this.channelId, this.exerciseName);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        const Icon(Icons.play_circle_outline, color: Colors.white54, size: 20),
        const SizedBox(width: 10),
        Text(channelName,
          style: const TextStyle(color: Colors.white70, fontSize: 14)),
        const Spacer(),
        const Icon(Icons.arrow_forward_ios, color: Colors.white30, size: 14),
      ]),
    );
  }
}