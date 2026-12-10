import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../bible.dart';
import '../prefs.dart';
import '../theme.dart';

/// Book list with a "Continue reading" card; tapping a book shows its chapters.
class BibleScreen extends StatefulWidget {
  const BibleScreen({super.key});

  @override
  State<BibleScreen> createState() => _BibleScreenState();
}

class _BibleScreenState extends State<BibleScreen> {
  final _books = watchBooks();

  void _read(BuildContext context, List<ChapterRef> all, int index) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ChapterScreen(chapters: all, initialIndex: index)));

  @override
  Widget build(BuildContext context) {
    final color = accent(context, bibleColor);
    return Scaffold(
      appBar: AppBar(title: const Text('New Testament')),
      body: StreamBuilder<List<Book>>(
        stream: _books,
        builder: (context, snap) {
          if (snap.hasError && !snap.hasData) return Center(child: Text('Could not load the New Testament: ${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final books = snap.data!;
          if (books.isEmpty) return const Center(child: Text('The New Testament has not been added yet.'));
          final all = allChapters(books);
          return ListenableBuilder(
            listenable: prefs,
            builder: (context, _) {
              final last = all.indexWhere((r) => chapterId(r.book.code, r.chapter) == prefs.lastChapter);
              return ListView(
                children: [
                  if (last >= 0)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: Card(
                        color: color.withValues(alpha: 0.12),
                        child: ListTile(
                          leading: Icon(Icons.bookmark, color: color),
                          title: const Text('Continue reading'),
                          subtitle: Text('${all[last].book.name} ${all[last].chapter}'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _read(context, all, last),
                        ),
                      ),
                    ),
                  for (final b in books)
                    ListTile(
                      title: Text(b.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('${b.chapters} ${b.chapters == 1 ? 'chapter' : 'chapters'}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _pickChapter(context, b, all),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  void _pickChapter(BuildContext context, Book book, List<ChapterRef> all) {
    if (book.chapters == 1) return _read(context, all, all.indexWhere((r) => r.book.code == book.code));
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(book.name, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Flexible(
                child: GridView.count(
                  crossAxisCount: 6,
                  shrinkWrap: true,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  children: [
                    for (var c = 1; c <= book.chapters; c++)
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                        onPressed: () {
                          Navigator.pop(sheet);
                          _read(context, all, all.indexWhere((r) => r.book.code == book.code && r.chapter == c));
                        },
                        child: Text('$c'),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One chapter per page; swipe for the next/previous chapter across books.
class ChapterScreen extends StatefulWidget {
  const ChapterScreen({super.key, required this.chapters, required this.initialIndex});

  final List<ChapterRef> chapters;
  final int initialIndex;

  @override
  State<ChapterScreen> createState() => _ChapterScreenState();
}

class _ChapterScreenState extends State<ChapterScreen> {
  late final _pages = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  ChapterRef get _ref => widget.chapters[_index];

  @override
  void initState() {
    super.initState();
    _remember();
  }

  void _remember() => prefs.setLastChapter(chapterId(_ref.book.code, _ref.chapter));

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: prefs,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Text('${_ref.book.name} ${_ref.chapter}'),
          actions: [
            IconButton(tooltip: 'Smaller text', onPressed: () => prefs.setFontSize(prefs.fontSize - 2), icon: const Icon(Icons.text_decrease)),
            IconButton(tooltip: 'Larger text', onPressed: () => prefs.setFontSize(prefs.fontSize + 2), icon: const Icon(Icons.text_increase)),
          ],
        ),
        body: PageView.builder(
          controller: _pages,
          itemCount: widget.chapters.length,
          onPageChanged: (i) {
            setState(() => _index = i);
            _remember();
          },
          itemBuilder: (context, i) => _Chapter(ref: widget.chapters[i], fontSize: prefs.fontSize),
        ),
      ),
    );
  }
}

class _Chapter extends StatefulWidget {
  const _Chapter({required this.ref, required this.fontSize});

  final ChapterRef ref;
  final double fontSize;

  @override
  State<_Chapter> createState() => _ChapterState();
}

class _ChapterState extends State<_Chapter> {
  late final _verses = watchChapter(widget.ref.book.code, widget.ref.chapter);

  void _copy(Verse v) {
    final ref = '${widget.ref.book.name} ${widget.ref.chapter}:${v.v}';
    Clipboard.setData(ClipboardData(text: '${v.t}\n– $ref'));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Copied $ref')));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return StreamBuilder<List<Verse>>(
      stream: _verses,
      builder: (context, snap) {
        if (snap.hasError && !snap.hasData) return Center(child: Text('Could not load this chapter: ${snap.error}'));
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        if (snap.data!.isEmpty) return const Center(child: Text('This chapter is not available offline yet.'));
        return ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 48),
          children: [
            for (final v in snap.data!)
              GestureDetector(
                onLongPress: () => _copy(v),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(
                        text: '${v.v}  ',
                        style: TextStyle(fontSize: widget.fontSize * 0.65, color: accent(context, bibleColor), fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: v.t),
                    ]),
                    style: TextStyle(fontSize: widget.fontSize, height: 1.55, color: scheme.onSurface),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
