import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

// Colours taken from the logo: forest green ring, gold cross, cream page.
const cream = Color(0xFFF8F3E6);
const forest = Color(0xFF2E4A27);
const gold = Color(0xFFB8862B);
const ink = Color(0xFF3B2F25);

// Accent per home card, as in the concept.
const songsColor = forest;
const dictionaryColor = Color(0xFF8A5A2B);
const quizColor = Color(0xFF5B3A8C);
const bibleColor = Color(0xFF1F3D6B);

// System serif fonts (Noto Serif on Android, Georgia on iOS) show â, á, ó, ô correctly and need no download.
final _serif = defaultTargetPlatform == TargetPlatform.iOS ? 'Georgia' : 'serif';

ThemeData buildTheme() {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: forest, primary: forest, secondary: gold, surface: cream),
    scaffoldBackgroundColor: cream,
    fontFamily: _serif,
  );
  return base.copyWith(
    appBarTheme: const AppBarTheme(backgroundColor: cream, foregroundColor: forest, centerTitle: false),
    textTheme: base.textTheme.apply(bodyColor: ink, displayColor: forest),
  );
}
