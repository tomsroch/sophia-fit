import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class FoodEntry {
  final String foodName, emoji, portionLabel;
  final int calories;
  final double protein, carbs, fat;
  final int mealIndex; // 0-5
  final DateTime date;

  const FoodEntry({
    required this.foodName, required this.emoji, required this.portionLabel,
    required this.calories, required this.protein, required this.carbs,
    required this.fat, required this.mealIndex, required this.date,
  });

  Map<String, dynamic> toJson() => {
    'foodName': foodName, 'emoji': emoji, 'portionLabel': portionLabel,
    'calories': calories, 'protein': protein, 'carbs': carbs, 'fat': fat,
    'mealIndex': mealIndex, 'date': date.toIso8601String(),
  };

  factory FoodEntry.fromJson(Map<String, dynamic> j) => FoodEntry(
    foodName: j['foodName'], emoji: j['emoji'], portionLabel: j['portionLabel'],
    calories: j['calories'], protein: (j['protein'] as num).toDouble(),
    carbs: (j['carbs'] as num).toDouble(), fat: (j['fat'] as num).toDouble(),
    mealIndex: j['mealIndex'], date: DateTime.parse(j['date']),
  );
}

class NutritionStore extends ChangeNotifier {
  final List<FoodEntry> _entries = [];
  int _goalCalories = 1800;

  List<FoodEntry> get entries => List.unmodifiable(_entries);
  int get goalCalories => _goalCalories;

  List<FoodEntry> entriesForDate(DateTime date) => _entries
    .where((e) => e.date.year == date.year &&
      e.date.month == date.month && e.date.day == date.day)
    .toList();

  List<FoodEntry> todayEntries() => entriesForDate(DateTime.now());

  int todayCalories() => todayEntries().fold(0, (s, e) => s + e.calories);
  double todayProtein() => todayEntries().fold(0.0, (s, e) => s + e.protein);
  double todayCarbs()   => todayEntries().fold(0.0, (s, e) => s + e.carbs);
  double todayFat()     => todayEntries().fold(0.0, (s, e) => s + e.fat);

  List<FoodEntry> entriesForMeal(int mealIndex) =>
    todayEntries().where((e) => e.mealIndex == mealIndex).toList();

  int mealCalories(int mealIndex) =>
    entriesForMeal(mealIndex).fold(0, (s, e) => s + e.calories);

  Future<void> addEntry(FoodEntry entry) async {
    _entries.add(entry);
    await _save();
    notifyListeners();
  }

  Future<void> removeEntry(int index) async {
    // index within today's entries
    final today = todayEntries();
    if (index < 0 || index >= today.length) return;
    _entries.remove(today[index]);
    await _save();
    notifyListeners();
  }

  Future<void> setGoal(int calories) async {
    _goalCalories = calories;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('calorie_goal', calories);
    notifyListeners();
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _goalCalories = prefs.getInt('calorie_goal') ?? 1800;
    final json = prefs.getString('nutrition_entries');
    if (json != null) {
      final List list = jsonDecode(json);
      _entries.addAll(list.map((e) => FoodEntry.fromJson(e)));
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('nutrition_entries',
      jsonEncode(_entries.map((e) => e.toJson()).toList()));
  }
}
