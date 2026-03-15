import 'package:flutter/material.dart';

// Paleta castanho mocha + blush rosé
const mocha900 = Color(0xFF3D2418);
const mocha800 = Color(0xFF6B4C3B);
const mocha700 = Color(0xFF7D5A47);
const mocha600 = Color(0xFF9B7B6A);
const mocha400 = Color(0xFFC9A99A);
const mocha200 = Color(0xFFE8C4B8);
const mocha100 = Color(0xFFF2D9CE);

const blush50  = Color(0xFFFBF5F2);
const blush100 = Color(0xFFF7EDE8);
const blush200 = Color(0xFFF0DDD5);
const blush300 = Color(0xFFE8CBBF);

const terra600 = Color(0xFFBF6B50);
const terra500 = Color(0xFFD4856A);
const terra300 = Color(0xFFE8B5A0);
const terra100 = Color(0xFFF7E0D8);

const warmWhite = Color(0xFFFFFFFF);
const charcoal  = Color(0xFF3A2A22);
const midGray   = Color(0xFF9E8880);
const lightGray = Color(0xFFEEE0D8);
const glassBorder = Color(0x55C9A99A);
const softShadow  = Color(0x22A07060);

final List<Color> phaseColors = [mocha600, terra500, mocha800];

LinearGradient get headerGradient => const LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  stops: [0.0, 0.6, 1.0],
  colors: [mocha900, mocha800, blush50],
);
