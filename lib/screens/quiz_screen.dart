import 'package:material_ui/material_ui.dart';

import '../prefs.dart';
import '../quiz.dart';
import '../theme.dart';

/// Pick a category; shows the best score for each.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final _questions = watchQuestions();

  @override
  Widget build(BuildContext context) {
    final color = accent(context, quizColor);
    return Scaffold(
      appBar: AppBar(title: const Text('Bible Quiz')),
      body: StreamBuilder<List<Question>>(
        stream: _questions,
        builder: (context, snap) {
          if (snap.hasError && !snap.hasData) return Center(child: Text('Could not load the quiz: ${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final all = snap.data!;
          if (all.isEmpty) return const Center(child: Text('No quiz questions yet.'));
          return ListenableBuilder(
            listenable: prefs,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final c in categoriesOf(all))
                  Card(
                    child: ListTile(
                      leading: Icon(c == mixed ? Icons.shuffle : Icons.menu_book, color: color),
                      title: Text(c, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${pickRound(all, c).length} questions · best ${prefs.bestScore(c)}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => QuizRoundScreen(all: all, category: c)),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class QuizRoundScreen extends StatefulWidget {
  const QuizRoundScreen({super.key, required this.all, required this.category});

  final List<Question> all;
  final String category;

  @override
  State<QuizRoundScreen> createState() => _QuizRoundScreenState();
}

class _QuizRoundScreenState extends State<QuizRoundScreen> {
  late List<Question> _round = pickRound(widget.all, widget.category);
  int _index = 0;
  int _score = 0;
  int? _picked;

  bool get _finished => _index >= _round.length;

  void _pick(int i) {
    if (_picked != null) return;
    setState(() {
      _picked = i;
      if (i == _round[_index].answer) _score++;
    });
  }

  void _next() {
    setState(() {
      _index++;
      _picked = null;
    });
    if (_finished) prefs.recordScore(widget.category, _score);
  }

  void _restart() => setState(() {
        _round = pickRound(widget.all, widget.category);
        _index = _score = 0;
        _picked = null;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_finished ? widget.category : '${widget.category} · ${_index + 1} of ${_round.length}')),
      body: SafeArea(child: _finished ? _result(context) : _question(context)),
    );
  }

  Widget _question(BuildContext context) {
    final q = _round[_index];
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        LinearProgressIndicator(value: _index / _round.length, color: accent(context, quizColor)),
        const SizedBox(height: 24),
        Text(q.question, style: text.headlineSmall?.copyWith(height: 1.3)),
        const SizedBox(height: 24),
        for (var i = 0; i < q.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _Option(
              label: '${'ABCD'[i]}. ${q.options[i]}',
              state: _picked == null
                  ? null
                  : i == q.answer
                      ? true
                      : i == _picked
                          ? false
                          : null,
              onTap: () => _pick(i),
            ),
          ),
        if (_picked != null) ...[
          const SizedBox(height: 8),
          Text(_picked == q.answer ? 'Correct!' : 'The answer is ${'ABCD'[q.answer]}. ${q.options[q.answer]}',
              style: text.titleMedium?.copyWith(color: _picked == q.answer ? Colors.green.shade600 : scheme.error)),
          if (q.reference != null) Text(q.reference!, style: text.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
          if (q.explanation != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(q.explanation!)),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _next,
            child: Text(_index + 1 == _round.length ? 'See score' : 'Next question'),
          ),
        ],
      ],
    );
  }

  Widget _result(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emoji_events, size: 64, color: gold),
            const SizedBox(height: 16),
            Text('$_score of ${_round.length}', style: text.displaySmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Best: ${prefs.bestScore(widget.category)}', style: text.titleMedium),
            const SizedBox(height: 32),
            FilledButton.icon(onPressed: _restart, icon: const Icon(Icons.replay), label: const Text('Play again')),
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
          ],
        ),
      ),
    );
  }
}

/// An answer button: null = not revealed, true = correct answer, false = the wrong one picked.
class _Option extends StatelessWidget {
  const _Option({required this.label, required this.state, required this.onTap});

  final String label;
  final bool? state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (state) { true => Colors.green.shade600, false => scheme.error, null => scheme.outline };
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        side: BorderSide(color: color, width: state == null ? 1 : 2),
        backgroundColor: state == null ? null : color.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label, style: TextStyle(fontSize: 17, color: scheme.onSurface))),
          if (state != null) Icon(state! ? Icons.check_circle : Icons.cancel, color: color),
        ],
      ),
    );
  }
}
