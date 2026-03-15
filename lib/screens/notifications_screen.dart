import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../data/notification_service.dart';
import '../theme/colors.dart';
import '../theme/widgets.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _enabled = false;
  int _hour = 9;
  int _minute = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await NotificationService.loadSchedule();
    setState(() {
      _hour = data['hour'] as int;
      _minute = data['minute'] as int;
      _enabled = data['enabled'] as bool;
      _loading = false;
    });
  }

  Future<void> _toggle(bool value) async {
    if (kIsWeb) {
      _showWebWarning();
      return;
    }
    if (value) {
      final granted = await NotificationService.requestPermission();
      if (!granted && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('É preciso permissão para enviar notificações, amor.')),
        );
        return;
      }
      await NotificationService.scheduleDailyReminder(_hour, _minute);
    } else {
      await NotificationService.cancelAll();
    }
    await NotificationService.saveSchedule(_hour, _minute, value);
    setState(() => _enabled = value);
    if (mounted && value) _showConfirmation();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _hour, minute: _minute),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: mocha800,
            onPrimary: warmWhite,
            surface: blush50,
          ),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;
    setState(() { _hour = picked.hour; _minute = picked.minute; });
    if (_enabled) {
      if (kIsWeb) { _showWebWarning(); return; }
      await NotificationService.scheduleDailyReminder(_hour, _minute);
    }
    await NotificationService.saveSchedule(_hour, _minute, _enabled);
  }

  void _showConfirmation() {
    final notifHour = _minute >= 30 ? _hour : (_hour == 0 ? 23 : _hour - 1);
    final notifMin = _minute >= 30 ? _minute - 30 : _minute + 30;
    final t = '${notifHour.toString().padLeft(2, '0')}:${notifMin.toString().padLeft(2, '0')}';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Notificação agendada para as $t todos os dias ✓'),
        backgroundColor: mocha800,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showWebWarning() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Notificações funcionam apenas no iPhone/Android, não no browser.'),
        backgroundColor: terra500,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  String get _timeLabel {
    final h = _hour.toString().padLeft(2, '0');
    final m = _minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String get _notifTimeLabel {
    int nh = _hour;
    int nm = _minute - 30;
    if (nm < 0) { nm += 60; nh = nh == 0 ? 23 : nh - 1; }
    return '${nh.toString().padLeft(2, '0')}:${nm.toString().padLeft(2, '0')}';
  }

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
                Text('Lembretes', style: TextStyle(fontSize: 11, color: mocha200, letterSpacing: 1.5)),
                SizedBox(height: 4),
                Text('Notificações', style: TextStyle(fontFamily: 'Georgia', fontSize: 26,
                  fontWeight: FontWeight.bold, color: blush50)),
              ]),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(delegate: SliverChildListDelegate([

              // Main toggle card
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  Row(children: [
                    Container(
                      width: 50, height: 50,
                      decoration: BoxDecoration(
                        color: _enabled ? mocha800 : lightGray,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Text(_enabled ? '🔔' : '🔕',
                        style: const TextStyle(fontSize: 22)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Lembrete diário',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: charcoal)),
                      Text(_enabled
                        ? 'Ativo — notificação às $_notifTimeLabel'
                        : 'Desativado',
                        style: const TextStyle(fontSize: 12, color: midGray)),
                    ])),
                    Switch(
                      value: _enabled,
                      onChanged: _loading ? null : _toggle,
                      activeThumbColor: mocha800,
                    ),
                  ]),
                  if (_enabled) ...[
                    const SizedBox(height: 16),
                    const Divider(color: lightGray, height: 1),
                    const SizedBox(height: 16),
                    Row(children: [
                      const Text('Hora do treino',
                        style: TextStyle(fontSize: 14, color: charcoal, fontWeight: FontWeight.w500)),
                      const Spacer(),
                      GestureDetector(
                        onTap: _pickTime,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: mocha800,
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Text(_timeLabel,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold,
                              color: warmWhite, fontFamily: 'Georgia')),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Row(children: [
                      const Spacer(),
                      Text('Notificação enviada às $_notifTimeLabel',
                        style: const TextStyle(fontSize: 12, color: midGray)),
                    ]),
                  ],
                ]),
              ),

              const SizedBox(height: 20),

              // Info cards
              const _InfoCard(
                emoji: '⏰',
                title: 'Como funciona',
                body: 'Escolhe a hora que planeias treinar. Recebes uma notificação de motivação 30 minutos antes, todos os dias.',
              ),
              const SizedBox(height: 10),
              const _InfoCard(
                emoji: '💬',
                title: 'Mensagens',
                body: 'As notificações têm mensagens de motivação diferentes para te animar antes de cada treino.',
              ),
              const SizedBox(height: 10),
              const _InfoCard(
                emoji: '📱',
                title: 'Disponibilidade',
                body: 'As notificações funcionam no iPhone e Android. No browser não são suportadas.',
              ),

              const SizedBox(height: 24),

              // Time picker button when disabled
              if (!_enabled && !_loading)
                Column(children: [
                  const Text('Hora do treino',
                    style: TextStyle(fontSize: 13, color: midGray, letterSpacing: 1)),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: _pickTime,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                      decoration: BoxDecoration(
                        color: warmWhite,
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(color: lightGray),
                      ),
                      child: Text(_timeLabel,
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold,
                          color: charcoal, fontFamily: 'Georgia')),
                    ),
                  ),
                  const SizedBox(height: 16),
                  PillButton(
                    text: '🔔  Ativar lembrete',
                    onTap: () => _toggle(true),
                  ),
                ]),
            ])),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String emoji, title, body;
  const _InfoCard({required this.emoji, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: warmWhite, borderRadius: BorderRadius.circular(18)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: charcoal)),
          const SizedBox(height: 3),
          Text(body, style: const TextStyle(fontSize: 13, color: midGray, height: 1.4)),
        ])),
      ]),
    );
  }
}
