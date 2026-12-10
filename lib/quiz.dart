import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'song.dart';

class Question {
  Question({required this.question, required this.options, required this.answer, required this.category, this.reference, this.explanation});

  factory Question.fromMap(Map<String, dynamic> m) => Question(
        question: m['question'] as String,
        options: List<String>.from(m['options'] as List),
        answer: (m['answer'] as num).toInt(),
        category: m['category'] as String,
        reference: m['reference'] as String?,
        explanation: m['explanation'] as String?,
      );

  final String question;
  final List<String> options;
  final int answer;
  final String category;
  final String? reference;
  final String? explanation;
}

const mixed = 'Mixed';
const roundLength = 10;

/// Categories in the order they first appear in the sheet, then Mixed.
List<String> categoriesOf(List<Question> all) => [...{for (final q in all) q.category}, mixed];

/// Up to [roundLength] random questions from [category] (or all of them for Mixed).
List<Question> pickRound(List<Question> all, String category, [Random? random]) {
  final pool = all.where((q) => category == mixed || q.category == category).toList()..shuffle(random);
  return pool.take(roundLength).toList();
}

/// quiz/{id} documents, written by tool/import_content.mjs.
Stream<List<Question>> watchQuestions() async* {
  if (!firebaseReady) {
    yield [];
    return;
  }
  yield* FirebaseFirestore.instance
      .collection('quiz')
      .snapshots()
      .map((snap) => snap.docs.map((d) => Question.fromMap(d.data())).toList());
}
