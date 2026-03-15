import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Mapa: dia da semana (1=seg..7=dom) -> índice do treino (0,1,2,3 = A,B,C,D ou null = descanso)
// Plano: seg=A, ter=B, qui=C, sab=D, resto=descanso
const _weekdayToTrainDay = {1: 0, 2: 1, 4: 2, 6: 3};

// Sessões por fase (fase 0: 3 sessões, fase 1: 3, fase 2: 3)
// Rotação simples: dia A=sessão 0, B=sessão 1, C=sessão 0, D=sessão 1 (alterna)
class TodaySession {
  final int phaseIndex;
  final int sessionIndex;
  final int trainDayIndex; // 0=A,1=B,2=C,3=D
  const TodaySession(this.phaseIndex, this.sessionIndex, this.trainDayIndex);
}

class ProgressStore extends ChangeNotifier {
  final Set<String> _checkedDays = {};
  final Map<int, String> _photoUris = {};
  DateTime? _startDate;

  Set<String> get checkedDays => _checkedDays;
  Map<int, String> get photoUris => _photoUris;
  DateTime? get startDate => _startDate;

  int get totalChecked => _checkedDays.length;
  double get overallRatio => (_checkedDays.length / 80.0).clamp(0.0, 1.0);

  /// Returns today's recommended session, or null if rest day
  TodaySession? get todaySession {
    final today = DateTime.now();
    final trainDayIndex = _weekdayToTrainDay[today.weekday];
    if (trainDayIndex == null) return null; // descanso

    // Figure out which week we're on
    final start = _startDate ?? today;
    final weeksSinceStart = today.difference(start).inDays ~/ 7;
    final weekIndex = weeksSinceStart.clamp(0, 19);

    // Phase: 0-7 = fase 1, 8-15 = fase 2, 16-19 = fase 3
    int phaseIndex;
    if (weekIndex < 8) phaseIndex = 0;
    else if (weekIndex < 16) phaseIndex = 1;
    else phaseIndex = 2;

    // Session rotation: A->0, B->1, C->2, D->0 (cycle through 3 sessions)
    final sessionIndex = trainDayIndex % 3;

    return TodaySession(phaseIndex, sessionIndex, trainDayIndex);
  }

  bool get isTodayRestDay => _weekdayToTrainDay[DateTime.now().weekday] == null;

  Future<void> setStartDate(DateTime date) async {
    _startDate = date;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('start_date', date.toIso8601String());
    notifyListeners();
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final days = prefs.getStringList('checkedDays') ?? [];
    _checkedDays.addAll(days);
    for (int i = 0; i < 5; i++) {
      final path = prefs.getString('photo_$i');
      if (path != null) _photoUris[i] = path;
    }
    final startStr = prefs.getString('start_date');
    if (startStr != null) _startDate = DateTime.tryParse(startStr);
    notifyListeners();
  }

  Future<void> toggleDay(int weekIndex, int dayIndex) async {
    final key = '$weekIndex-$dayIndex';
    if (_checkedDays.contains(key)) {
      _checkedDays.remove(key);
    } else {
      _checkedDays.add(key);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('checkedDays', _checkedDays.toList());
    notifyListeners();
  }

  bool isDayChecked(int weekIndex, int dayIndex) =>
      _checkedDays.contains('$weekIndex-$dayIndex');

  double weekRatio(int weekIndex) {
    final checked = List.generate(4, (i) => isDayChecked(weekIndex, i))
        .where((v) => v).length;
    return checked / 4.0;
  }

  Future<void> setPhoto(int monthIndex, String path) async {
    _photoUris[monthIndex] = path;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('photo_$monthIndex', path);
    notifyListeners();
  }
}