import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:khristoni_lama/dictionary.dart';
import 'package:khristoni_lama/quiz.dart';

void main() {
  final words = [
    Entry(word: 'Isor', meaning: 'God'),
    Entry(word: 'âni', meaning: 'my'),
    Entry(word: 'boi', meaning: 'book'),
    Entry(word: 'rchahmung', meaning: 'song, hymn'),
  ];

  test('dictionary search works both ways, ignores accents, ranks prefixes first', () {
    expect(searchDictionary(words, '').length, 4);
    expect(searchDictionary(words, 'god').single.word, 'Isor');
    expect(searchDictionary(words, 'ani').single.word, 'âni');
    expect(searchDictionary(words, 'HYMN').single.word, 'rchahmung');
    // "song" starts with "so" so it ranks before "Isor", which only contains it.
    expect(searchDictionary(words, 'so').map((e) => e.word), ['rchahmung', 'Isor']);
  });

  Question q(String c) => Question(question: 'q', options: ['a', 'b', 'c', 'd'], answer: 0, category: c);

  test('quiz rounds stay inside the category and cap at the round length', () {
    final all = [for (var i = 0; i < 15; i++) q('Gospels'), q('Old Testament'), q('Old Testament')];
    expect(categoriesOf(all), ['Gospels', 'Old Testament', mixed]);
    expect(pickRound(all, 'Old Testament', Random(1)).length, 2);
    expect(pickRound(all, 'Gospels', Random(1)).every((x) => x.category == 'Gospels'), isTrue);
    expect(pickRound(all, mixed, Random(1)).length, roundLength);
  });
}
