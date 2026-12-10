import 'package:material_ui/material_ui.dart';

import '../song.dart';
import 'song_screen.dart';

class SongListScreen extends StatefulWidget {
  const SongListScreen({super.key, this.autofocusSearch = false});

  final bool autofocusSearch;

  @override
  State<SongListScreen> createState() => _SongListScreenState();
}

class _SongListScreenState extends State<SongListScreen> {
  final _songs = watchSongs();
  String _query = '';
  bool _alphabetical = false;

  List<Song> _visible(List<Song> all) {
    final list = all.where((s) => s.matches(_query)).toList();
    if (_alphabetical) list.sort((a, b) => fold(a.title).compareTo(fold(b.title)));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Song Book'),
        actions: [
          IconButton(
            tooltip: _alphabetical ? 'Sort by number' : 'Sort A–Z',
            onPressed: () => setState(() => _alphabetical = !_alphabetical),
            icon: Icon(_alphabetical ? Icons.format_list_numbered : Icons.sort_by_alpha),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              autofocus: widget.autofocusSearch,
              onChanged: (q) => setState(() => _query = q),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search number, title or words',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
          ),
        ),
      ),
      body: SongsBuilder(
        stream: _songs,
        builder: (context, all) {
          final songs = _visible(all);
          if (songs.isEmpty) return const Center(child: Text('No songs found'));
          return SongListView(songs: songs, query: _query);
        },
      ),
    );
  }
}

/// Shows a spinner or error until the songs stream has data.
class SongsBuilder extends StatelessWidget {
  const SongsBuilder({super.key, required this.stream, required this.builder});

  final Stream<List<Song>> stream;
  final Widget Function(BuildContext context, List<Song> songs) builder;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Song>>(
      stream: stream,
      builder: (context, snap) {
        if (snap.hasError && !snap.hasData) return Center(child: Text('Could not load songs: ${snap.error}'));
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        return builder(context, snap.data!);
      },
    );
  }
}

/// Numbered song rows; tapping opens the song, and swiping there follows this list's order.
class SongListView extends StatelessWidget {
  const SongListView({super.key, required this.songs, this.query = ''});

  final List<Song> songs;
  final String query;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return ListView.separated(
      itemCount: songs.length,
      separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
      itemBuilder: (context, i) {
        final song = songs[i];
        final line = song.lineMatching(query);
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: primary.withValues(alpha: 0.12),
            foregroundColor: primary,
            child: Text('${song.number}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          ),
          title: Text(song.title),
          subtitle: line == null ? null : Text(line, maxLines: 1, overflow: TextOverflow.ellipsis),
          onTap: () {
            FocusScope.of(context).unfocus();
            Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => SongScreen(songs: songs, initialIndex: i)));
          },
        );
      },
    );
  }
}
