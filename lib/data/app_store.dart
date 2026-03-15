import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

// ── Weight log per exercise ──────────────────────────────────────────────────
class SetLog {
  final double weight; // kg
  final int reps;
  final DateTime date;
  SetLog({required this.weight, required this.reps, required this.date});

  Map<String, dynamic> toJson() => {
    'weight': weight, 'reps': reps, 'date': date.toIso8601String()
  };
  factory SetLog.fromJson(Map<String, dynamic> j) => SetLog(
    weight: (j['weight'] as num).toDouble(),
    reps: j['reps'] as int,
    date: DateTime.parse(j['date'] as String),
  );
}

// ── Workout session record ───────────────────────────────────────────────────
class WorkoutRecord {
  final DateTime date;
  final int phaseIndex;
  final int sessionIndex;
  final String sessionTitle;
  final int durationSeconds;
  final String? note;
  WorkoutRecord({
    required this.date, required this.phaseIndex, required this.sessionIndex,
    required this.sessionTitle, required this.durationSeconds, this.note,
  });

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(), 'phaseIndex': phaseIndex,
    'sessionIndex': sessionIndex, 'sessionTitle': sessionTitle,
    'durationSeconds': durationSeconds, 'note': note,
  };
  factory WorkoutRecord.fromJson(Map<String, dynamic> j) => WorkoutRecord(
    date: DateTime.parse(j['date'] as String),
    phaseIndex: j['phaseIndex'] as int,
    sessionIndex: j['sessionIndex'] as int,
    sessionTitle: j['sessionTitle'] as String,
    durationSeconds: j['durationSeconds'] as int,
    note: j['note'] as String?,
  );
}

// ── Body weight entry ────────────────────────────────────────────────────────
class WeightEntry {
  final DateTime date;
  final double kg;
  WeightEntry({required this.date, required this.kg});

  Map<String, dynamic> toJson() => {'date': date.toIso8601String(), 'kg': kg};
  factory WeightEntry.fromJson(Map<String, dynamic> j) => WeightEntry(
    date: DateTime.parse(j['date'] as String),
    kg: (j['kg'] as num).toDouble(),
  );
}

// ── Tomas quotes ────────────────────────────────────────────────────────────
const tomasQuotes = [
  'Estou tão orgulhoso de ti, Sophia 💛',
  'Cada treino que fazes mostra o quanto te importas contigo. Isso é lindo.',
  'Nos dias difíceis lembra-te: eu acredito em ti sempre 🌸',
  'Vês aquele progresso? Foste tu que fizeste isso acontecer.',
  'Não desistas. Eu estou aqui e vejo o teu esforço todos os dias.',
  'A versão mais forte de ti já está a aparecer. Continua 💪',
  'Sophia, tu és mais forte do que pensas. Sempre foste.',
  'Estou sempre aqui se precisares de mim — para treino ou para qualquer coisa 💛',
];

// ── Main store ───────────────────────────────────────────────────────────────
class AppStore extends ChangeNotifier {
  // Exercise weight logs: key = exerciseName
  final Map<String, List<SetLog>> _exerciseLogs = {};

  // Workout history
  final List<WorkoutRecord> _workoutHistory = [];

  // Body weight log
  final List<WeightEntry> _weightLog = [];

  // Streak
  int _streak = 0;

  // Getters
  Map<String, List<SetLog>> get exerciseLogs => _exerciseLogs;
  List<WorkoutRecord> get workoutHistory => List.unmodifiable(_workoutHistory);
  List<WeightEntry> get weightLog => List.unmodifiable(_weightLog);
  int get streak => _streak;

  List<SetLog> logsFor(String exerciseName) =>
      _exerciseLogs[exerciseName] ?? [];

  SetLog? lastLogFor(String exerciseName) {
    final logs = logsFor(exerciseName);
    if (logs.isEmpty) return null;
    return logs.last;
  }

  // Workouts per week map for chart
  Map<String, int> get workoutsPerWeek {
    final map = <String, int>{};
    for (final r in _workoutHistory) {
      final monday = r.date.subtract(Duration(days: r.date.weekday - 1));
      final key = '${monday.day}/${monday.month}';
      map[key] = (map[key] ?? 0) + 1;
    }
    return map;
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    // Exercise logs
    final logsJson = prefs.getString('exercise_logs');
    if (logsJson != null) {
      final Map<String, dynamic> decoded = jsonDecode(logsJson);
      decoded.forEach((key, value) {
        _exerciseLogs[key] = (value as List)
            .map((e) => SetLog.fromJson(e as Map<String, dynamic>))
            .toList();
      });
    }

    // Workout history
    final histJson = prefs.getString('workout_history');
    if (histJson != null) {
      final List decoded = jsonDecode(histJson);
      _workoutHistory.addAll(
          decoded.map((e) => WorkoutRecord.fromJson(e as Map<String, dynamic>)));
    }

    // Weight log
    final weightJson = prefs.getString('weight_log');
    if (weightJson != null) {
      final List decoded = jsonDecode(weightJson);
      _weightLog.addAll(
          decoded.map((e) => WeightEntry.fromJson(e as Map<String, dynamic>)));
    }

    _recalcStreak();
    notifyListeners();
  }

  Future<void> logSet(String exerciseName, double weight, int reps) async {
    _exerciseLogs.putIfAbsent(exerciseName, () => []);
    _exerciseLogs[exerciseName]!.add(SetLog(
      weight: weight, reps: reps, date: DateTime.now()));
    await _saveExerciseLogs();
    notifyListeners();
  }

  Future<void> addWorkoutRecord(WorkoutRecord record) async {
    _workoutHistory.insert(0, record);
    _recalcStreak();
    await _saveHistory();
    notifyListeners();
  }

  Future<void> updateNote(int index, String note) async {
    if (index < 0 || index >= _workoutHistory.length) return;
    final r = _workoutHistory[index];
    _workoutHistory[index] = WorkoutRecord(
      date: r.date, phaseIndex: r.phaseIndex, sessionIndex: r.sessionIndex,
      sessionTitle: r.sessionTitle, durationSeconds: r.durationSeconds, note: note,
    );
    await _saveHistory();
    notifyListeners();
  }

  Future<void> addWeightEntry(double kg) async {
    _weightLog.add(WeightEntry(date: DateTime.now(), kg: kg));
    await _saveWeightLog();
    notifyListeners();
  }

  void _recalcStreak() {
    if (_workoutHistory.isEmpty) { _streak = 0; return; }
    final dates = _workoutHistory.map((r) {
      final d = r.date;
      return DateTime(d.year, d.month, d.day);
    }).toSet().toList()..sort((a, b) => b.compareTo(a));

    int streak = 1;
    for (int i = 1; i < dates.length; i++) {
      if (dates[i - 1].difference(dates[i]).inDays == 1) {
        streak++;
      } else {
        break;
      }
    }
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final diff = todayDate.difference(dates.first).inDays;
    _streak = diff <= 1 ? streak : 0;
  }

  Future<void> _saveExerciseLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final map = _exerciseLogs.map((k, v) => MapEntry(k, v.map((e) => e.toJson()).toList()));
    await prefs.setString('exercise_logs', jsonEncode(map));
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('workout_history', jsonEncode(_workoutHistory.map((e) => e.toJson()).toList()));
  }

  Future<void> _saveWeightLog() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('weight_log', jsonEncode(_weightLog.map((e) => e.toJson()).toList()));
  }
}
