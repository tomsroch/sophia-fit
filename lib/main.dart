import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'data/progress_store.dart';
import 'data/app_store.dart';
import 'data/nutrition_store.dart';
import 'data/notification_service.dart';
import 'screens/home_screen.dart';
import 'screens/workouts_screen.dart';
import 'screens/train_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/tips_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/nutrition_screen.dart';
import 'theme/app_theme.dart';
import 'theme/colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  await NotificationService.init();
  final progressStore = ProgressStore();
  final appStore = AppStore();
  final nutritionStore = NutritionStore();
  await progressStore.load();
  await appStore.load();
  await nutritionStore.load();
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: progressStore),
      ChangeNotifierProvider.value(value: appStore),
      ChangeNotifierProvider.value(value: nutritionStore),
    ],
    child: const SophiaFitApp(),
  ));
}

class SophiaFitApp extends StatelessWidget {
  const SophiaFitApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sophia Fit',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const _Shell(),
    );
  }
}

class _Shell extends StatefulWidget {
  const _Shell();
  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(onStartTrain: () => setState(() => _index = 2)),
      const WorkoutsScreen(),
      const TrainScreen(),
      const ProgressScreen(),
      const NutritionScreen(),
      const TipsScreen(),
      const NotificationsScreen(),
    ];
    return Scaffold(
      backgroundColor: blush50,
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: _FloatingNav(index: _index, onTap: (i) => setState(() => _index = i)),
    );
  }
}

class _FloatingNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const _FloatingNav({required this.index, required this.onTap});
  static const _icons = ['🏠', '💪', '▶', '📊', '🥗', '💡', '🔔'];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.93),
            borderRadius: BorderRadius.circular(50),
            border: Border.all(color: glassBorder),
            boxShadow: [BoxShadow(color: softShadow, blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(_icons.length, (i) {
              final sel = index == i;
              return GestureDetector(
                onTap: () => onTap(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: sel ? 56 : 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: sel ? mocha800 : Colors.transparent,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  alignment: Alignment.center,
                  child: Text(_icons[i], style: TextStyle(
                    fontSize: sel ? 20 : 18,
                    color: (_icons[i] == '▶' && sel) ? warmWhite : null,
                    fontWeight: _icons[i] == '▶' ? FontWeight.bold : FontWeight.normal,
                  )),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}