import 'package:material_ui/material_ui.dart';

import '../prefs.dart';
import '../song.dart';
import '../theme.dart';

/// Lyrics of one song; swipe sideways for the next/previous song in the list it was opened from.
class SongScreen extends StatefulWidget {
  const SongScreen({super.key, required this.songs, required this.initialIndex});

  final List<Song> songs;
  final int initialIndex;

  @override
  State<SongScreen> createState() => _SongScreenState();
}

class _SongScreenState extends State<SongScreen> {
  late final _pages = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  Song get _song => widget.songs[_index];

  @override
  void initState() {
    super.initState();
    prefs.addToHistory(_song.number);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: prefs,
      builder: (context, _) {
        final favourite = prefs.isFavourite(_song.number);
        return Scaffold(
          appBar: AppBar(
            title: Text('Song ${_song.number}'),
            actions: [
              IconButton(
                tooltip: favourite ? 'Remove from favourites' : 'Add to favourites',
                onPressed: () => prefs.toggleFavourite(_song.number),
                icon: Icon(favourite ? Icons.favorite : Icons.favorite_border, color: favourite ? Colors.red.shade400 : null),
              ),
              IconButton(tooltip: 'Smaller text', onPressed: () => prefs.setFontSize(prefs.fontSize - 2), icon: const Icon(Icons.text_decrease)),
              IconButton(tooltip: 'Larger text', onPressed: () => prefs.setFontSize(prefs.fontSize + 2), icon: const Icon(Icons.text_increase)),
            ],
          ),
          body: PageView.builder(
            controller: _pages,
            itemCount: widget.songs.length,
            onPageChanged: (i) {
              setState(() => _index = i);
              prefs.addToHistory(_song.number);
            },
            itemBuilder: (context, i) => _Lyrics(song: widget.songs[i], fontSize: prefs.fontSize),
          ),
        );
      },
    );
  }
}

class _Lyrics extends StatelessWidget {
  const _Lyrics({required this.song, required this.fontSize});

  final Song song;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final body = TextStyle(fontSize: fontSize, height: 1.5, color: scheme.onSurface);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 48),
      children: [
        Text(song.title, style: TextStyle(fontSize: fontSize + 5, fontWeight: FontWeight.w700, color: scheme.primary, height: 1.3)),
        const SizedBox(height: 20),
        for (final stanza in song.lyrics.split(RegExp(r'\n\s*\n')))
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: stanza.startsWith('Kcha')
                ? Container(
                    padding: const EdgeInsets.only(left: 14),
                    decoration: const BoxDecoration(border: Border(left: BorderSide(color: gold, width: 3))),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Kcha', style: TextStyle(fontSize: fontSize * 0.7, color: gold, fontWeight: FontWeight.w700, letterSpacing: 1)),
                        Text(stanza.replaceFirst(RegExp(r'^Kcha\s*:?-?\s*'), ''), style: body.copyWith(fontStyle: FontStyle.italic)),
                      ],
                    ),
                  )
                : Text(stanza, style: body),
          ),
      ],
    );
  }
}
