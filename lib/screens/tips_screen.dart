import 'package:flutter/material.dart';
import '../data/workout_data.dart';
import '../data/app_store.dart';
import '../theme/colors.dart';
import '../theme/widgets.dart';

class TipsScreen extends StatefulWidget {
  const TipsScreen({super.key});
  @override
  State<TipsScreen> createState() => _TipsState();
}

class _TipsState extends State<TipsScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final tips = [progressionTips, kneeCareTips, lifestyleTips][_tab];
    final hero = [
      ('📈', 'Regra dos 2+2', 'Quando conseguires fazer as reps com facilidade em 2 treinos seguidos, aumenta a carga.'),
      ('🦵', 'Protege o teu joelho', 'Exercicios escolhidos para fortalecer os musculos sem impacto direto na articulacao.'),
      ('💚', 'Resultados vem de dentro', 'Treino, sono, nutricao e hidratacao funcionam em conjunto. Nenhum substitui o outro.'),
    ][_tab];
    final gradients = [
      [mocha800, mocha700], [terra600, terra500], [mocha700, mocha600],
    ][_tab];

    return Scaffold(
      backgroundColor: blush50,
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: Container(
            decoration: BoxDecoration(gradient: headerGradient),
            padding: const EdgeInsets.fromLTRB(24, 64, 24, 36),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Conselhos', style: TextStyle(fontSize: 11, color: mocha200, letterSpacing: 1.5)),
              SizedBox(height: 4),
              Text('Dicas', style: TextStyle(fontFamily: 'Georgia', fontSize: 26,
                fontWeight: FontWeight.bold, color: blush50)),
            ]),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
          sliver: SliverToBoxAdapter(
            child: Row(children: [
              _tab_(context, 'Progressao', 0),
              const SizedBox(width: 8),
              _tab_(context, 'Joelho', 1),
              const SizedBox(width: 8),
              Expanded(child: _tab_(context, 'Estilo de vida', 2, expanded: true)),
            ]),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
          sliver: SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: gradients),
                borderRadius: BorderRadius.circular(24)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(hero.$1, style: const TextStyle(fontSize: 28)),
                const SizedBox(height: 10),
                Text(hero.$2, style: const TextStyle(fontFamily: 'Georgia', fontSize: 18,
                  fontWeight: FontWeight.bold, color: warmWhite)),
                const SizedBox(height: 6),
                Text(hero.$3, style: TextStyle(fontSize: 13,
                  color: Colors.white.withOpacity(0.85), height: 1.5)),
              ]),
            ),
          ),
        ),

        // Tomas section in Estilo de vida tab
        if (_tab == 2) ...[
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
            sliver: SliverToBoxAdapter(child: SectionLabel('DO TOMAS')),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(delegate: SliverChildBuilderDelegate((ctx, i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [mocha800.withOpacity(0.9), terra600.withOpacity(0.8)]),
                    borderRadius: BorderRadius.circular(18)),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('💛', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 10),
                    Expanded(child: Text(tomasQuotes[i], style: const TextStyle(
                      fontSize: 13, color: warmWhite, height: 1.4,
                      fontStyle: FontStyle.italic))),
                  ]),
                ),
              );
            }, childCount: tomasQuotes.length)),
          ),
        ],

        const SliverPadding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
          sliver: SliverToBoxAdapter(child: SectionLabel('CONSELHOS')),
        ),

        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          sliver: SliverList(delegate: SliverChildBuilderDelegate(
            (ctx, i) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _TipCard(tips[i]),
            ),
            childCount: tips.length,
          )),
        ),
      ]),
    );
  }

  Widget _tab_(BuildContext context, String label, int index, {bool expanded = false}) {
    final sel = _tab == index;
    final pill = GestureDetector(
      onTap: () => setState(() => _tab = index),
      child: Container(
        height: 36, alignment: Alignment.center,
        padding: expanded ? null : const EdgeInsets.symmetric(horizontal: 16),
        width: expanded ? double.infinity : null,
        decoration: BoxDecoration(
          color: sel ? mocha800 : warmWhite,
          borderRadius: BorderRadius.circular(50)),
        child: Text(label, style: TextStyle(
          fontSize: 13, color: sel ? warmWhite : midGray,
          fontWeight: sel ? FontWeight.w600 : FontWeight.normal)),
      ),
    );
    return expanded ? Expanded(child: pill) : pill;
  }
}

class _TipCard extends StatelessWidget {
  final TipItem tip;
  const _TipCard(this.tip);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: warmWhite, borderRadius: BorderRadius.circular(18)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 46, height: 46,
          decoration: BoxDecoration(color: blush200, borderRadius: BorderRadius.circular(14)),
          alignment: Alignment.center,
          child: Text(tip.emoji, style: const TextStyle(fontSize: 22))),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tip.title, style: const TextStyle(fontSize: 15,
            fontWeight: FontWeight.w600, color: charcoal)),
          const SizedBox(height: 4),
          Text(tip.body, style: const TextStyle(fontSize: 13, color: midGray, height: 1.5)),
        ])),
      ]),
    );
  }
}