import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

// Colours taken from the logo: forest green ring, gold cross, cream page.
const cream = Color(0xFFF8F3E6);
const forest = Color(0xFF2E4A27);
const gold = Color(0xFFB8862B);
const ink = Color(0xFF3B2F25);
const night = Color(0xFF181B16);

// Accent per home card, as in the concept.
const songsColor = forest;
const dictionaryColor = Color(0xFF8A5A2B);
const quizColor = Color(0xFF5B3A8C);
const bibleColor = Color(0xFF1F3D6B);

/// The dark accents above are unreadable on a dark page, so lighten them there.
Color accent(BuildContext context, Color c) =>
    Theme.of(context).brightness == Brightness.dark ? Color.lerp(c, Colors.white, 0.55)! : c;

// System serif fonts (Noto Serif on Android, Georgia on iOS) show â, á, ó, ô correctly and need no download.
final _serif = defaultTargetPlatform == TargetPlatform.iOS ? 'Georgia' : 'serif';

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = dark
      ? ColorScheme.fromSeed(seedColor: forest, brightness: brightness, secondary: gold, surface: night)
      : ColorScheme.fromSeed(seedColor: forest, primary: forest, secondary: gold, surface: cream, onSurface: ink);
  final base = ThemeData(colorScheme: scheme, scaffoldBackgroundColor: scheme.surface, fontFamily: _serif);
  return base.copyWith(
    appBarTheme: AppBarTheme(backgroundColor: scheme.surface, foregroundColor: scheme.primary, centerTitle: false),
    textTheme: base.textTheme.apply(bodyColor: scheme.onSurface, displayColor: scheme.primary),
  );
}
