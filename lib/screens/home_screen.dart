import 'package:material_ui/material_ui.dart';

import '../song.dart';
import '../theme.dart';
import 'bible_screen.dart';
import 'dictionary_screen.dart';
import 'quiz_screen.dart';
import 'song_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openSongs(BuildContext context, {bool search = false}) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => SongListScreen(autofocusSearch: search)));

  void _open(BuildContext context, Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  void _comingSoon(BuildContext context, String name) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('$name is coming soon')));

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Row(
              children: [
                ClipOval(child: Image.asset('assets/logo.png', width: 64, height: 64, semanticLabel: 'Khristoni Lama logo')),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Khristoni Lama', style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700, color: accent(context, forest))),
                      Text('Rchahmung • Dictionary • Quiz • Bible', style: text.bodySmall),
                    ],
                  ),
                ),
                IconButton.outlined(
                  tooltip: 'Search songs',
                  onPressed: () => _openSongs(context, search: true),
                  icon: const Icon(Icons.search),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const _VerseBanner(),
            const SizedBox(height: 20),
            StreamBuilder<Set<String>>(
              stream: watchHiddenSections(),
              initialData: const {},
              builder: (context, snap) {
                final hidden = snap.data ?? const {};
                // A section switched off in Firebase shows "Coming soon" instead of opening.
                VoidCallback open(String key, String name, Widget screen) =>
                    hidden.contains(key) ? () => _comingSoon(context, name) : () => _open(context, screen);
                String sub(String key, String text) => hidden.contains(key) ? 'Coming soon' : text;
                return GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.88,
                  children: [
                    _SectionCard(
                      number: 1, title: 'Song Book', subtitle: 'Uchoi rchahmung, 231 songs',
                      icon: Icons.library_music, color: songsColor, onTap: () => _openSongs(context),
                    ),
                    _SectionCard(
                      number: 2, title: 'Dictionary', subtitle: sub('dictionary', 'Kokborok and English words'),
                      icon: Icons.translate, color: dictionaryColor, onTap: open('dictionary', 'The Dictionary', const DictionaryScreen()),
                    ),
                    _SectionCard(
                      number: 3, title: 'Bible Quiz', subtitle: sub('quiz', 'Test your Bible knowledge'),
                      icon: Icons.quiz, color: quizColor, onTap: open('quiz', 'The Bible Quiz', const QuizScreen()),
                    ),
                    _SectionCard(
                      number: 4, title: 'New Testament', subtitle: sub('bible', 'Read the Kokborok Bible'),
                      icon: Icons.auto_stories, color: bibleColor, onTap: open('bible', 'The New Testament', const BibleScreen()),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _VerseBanner extends StatelessWidget {
  const _VerseBanner();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return StreamBuilder(
      stream: watchHomeVerse(),
      initialData: defaultVerse,
      builder: (context, snap) {
        final verse = snap.data ?? defaultVerse;
        return Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFE9C77B), Color(0xFFC08A3E), Color(0xFF4F6B3A)],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('“${verse.text}”',
                  style: text.titleMedium?.copyWith(color: Colors.white, height: 1.4, fontStyle: FontStyle.italic)),
              if (verse.ref.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text('– ${verse.ref}', style: text.bodyMedium?.copyWith(color: Colors.white)),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.number, required this.title, required this.subtitle,
    required this.icon, required this.color, required this.onTap,
  });

  final int number;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final color = accent(context, this.color);
    return Material(
      color: Color.alphaBlend(color.withValues(alpha: 0.07), dark ? night : Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: color.withValues(alpha: 0.35)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(radius: 26, backgroundColor: color.withValues(alpha: 0.15), child: Icon(icon, color: color, size: 28)),
              const SizedBox(height: 12),
              Text('$number. $title', style: text.titleMedium?.copyWith(color: color, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Expanded(child: Text(subtitle, overflow: TextOverflow.fade, style: text.bodySmall?.copyWith(color: color))),
              Align(
                alignment: Alignment.bottomRight,
                child: CircleAvatar(radius: 15, backgroundColor: this.color, child: const Icon(Icons.chevron_right, color: Colors.white, size: 20)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
