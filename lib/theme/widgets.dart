import 'package:flutter/material.dart';
import 'colors.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsets? padding;

  const GlassCard({super.key, required this.child, this.radius = 22, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [warmWhite.withOpacity(0.85), mocha100.withOpacity(0.55)],
        ),
        border: Border.all(color: glassBorder, width: 1),
        boxShadow: const [BoxShadow(color: softShadow, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: padding != null ? Padding(padding: padding!, child: child) : child,
      ),
    );
  }
}

class PillButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final Color? bg;
  final Color? fg;
  final double height;

  const PillButton({super.key, required this.text, required this.onTap,
    this.bg, this.fg, this.height = 52});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg ?? mocha800,
          foregroundColor: fg ?? warmWhite,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
          elevation: 0,
        ),
        child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class GlassPill extends StatelessWidget {
  final String text;
  const GlassPill(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        color: warmWhite.withOpacity(0.25),
        border: Border.all(color: warmWhite.withOpacity(0.6), width: 0.5),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12, color: warmWhite)),
    );
  }
}

class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(text,
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500,
        letterSpacing: 1.5, color: midGray));
  }
}

class AccentTag extends StatelessWidget {
  final String text;
  final Color color;
  const AccentTag(this.text, this.color, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        color: color.withOpacity(0.12),
      ),
      child: Text(text, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500)),
    );
  }
}
