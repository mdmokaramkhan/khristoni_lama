import 'package:material_ui/material_ui.dart';

import '../prefs.dart';
import '../song.dart';
import 'song_list_screen.dart';

/// Favourites or History: the songs whose numbers are saved on the phone, in saved order.
class SavedSongsScreen extends StatefulWidget {
  const SavedSongsScreen.favourites({super.key}) : history = false;
  const SavedSongsScreen.history({super.key}) : history = true;

  final bool history;

  @override
  State<SavedSongsScreen> createState() => _SavedSongsScreenState();
}

class _SavedSongsScreenState extends State<SavedSongsScreen> {
  final _songs = watchSongs();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: prefs,
      builder: (context, _) {
        final numbers = widget.history ? prefs.history : prefs.favourites;
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.history ? 'History' : 'Favourites'),
            actions: [
              if (widget.history && numbers.isNotEmpty)
                TextButton(onPressed: () => _confirmClear(context), child: const Text('Clear')),
            ],
          ),
          body: numbers.isEmpty
              ? _Empty(history: widget.history)
              : SongsBuilder(
                  stream: _songs,
                  builder: (context, all) {
                    final byNumber = {for (final s in all) s.number: s};
                    // A song deleted in Firestore simply drops out of the list.
                    final songs = [for (final n in numbers) ?byNumber[n]];
                    return SongListView(songs: songs);
                  },
                ),
        );
      },
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text('This removes the list of songs you have opened.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Clear')),
        ],
      ),
    );
    if (ok ?? false) await prefs.clearHistory();
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.history});

  final bool history;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(history ? Icons.history : Icons.favorite_border, size: 48, color: muted),
            const SizedBox(height: 12),
            Text(
              history ? 'Songs you open will appear here.' : 'Tap the heart on a song to save it here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted),
            ),
          ],
        ),
      ),
    );
  }
}
