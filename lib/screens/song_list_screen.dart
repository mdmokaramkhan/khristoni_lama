import 'package:material_ui/material_ui.dart';

import '../song.dart';
import '../theme.dart';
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
                fillColor: Colors.white,
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
          ),
        ),
      ),
      body: StreamBuilder<List<Song>>(
        stream: _songs,
        builder: (context, snap) {
          if (snap.hasError && !snap.hasData) return Center(child: Text('Could not load songs: ${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final songs = _visible(snap.data!);
          if (songs.isEmpty) return const Center(child: Text('No songs found'));
          return ListView.separated(
            itemCount: songs.length,
            separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
            itemBuilder: (context, i) {
              final song = songs[i];
              final line = song.lineMatching(_query);
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: forest.withValues(alpha: 0.12),
                  foregroundColor: forest,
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
        },
      ),
    );
  }
}
