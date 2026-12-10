// Run: npm test (from tool/)
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { readCsv, checkDictionary, groupByLetter, letterOf, checkQuiz } from './content.mjs';

test('dictionary rows: required fields and duplicates are reported by sheet row', () => {
  const rows = readCsv('word,meaning\nIsor,God\n,missing\nIsor,God\nâni,my\n');
  const { entries, errors } = checkDictionary(rows);
  assert.equal(entries.length, 2);
  assert.deepEqual(errors, ['Row 3: word and meaning are both required', 'Row 4: duplicate of row 2 (Isor)']);
});

test('letters ignore accents and case, other characters go under #', () => {
  assert.equal(letterOf('âni'), 'A');
  assert.equal(letterOf('Ṅo'), 'N');
  assert.equal(letterOf('1st'), '#');
  assert.deepEqual(Object.keys(groupByLetter([{ word: 'boi' }, { word: 'Âni' }, { word: 'Bagra' }])).sort(), ['A', 'B']);
});

test('quiz rows: answer letter becomes an index; bad rows are listed', () => {
  const rows = readCsv('question,option_a,option_b,option_c,option_d,answer,category\nQ1,a,b,c,d,c,Gospels\nQ2,a,b,,d,E,\n');
  const { questions, errors } = checkQuiz(rows);
  assert.equal(questions[0].answer, 2);
  assert.match(errors[0], /^Row 3: all four options are required; answer must be A, B, C or D \(got "E"\); category is empty$/);
});

test('the shipped templates pass the checks', () => {
  for (const [file, check] of [['templates/dictionary.csv', checkDictionary], ['templates/quiz.csv', checkQuiz]]) {
    const { errors } = check(readCsv(readFileSync(new URL(file, import.meta.url), 'utf8')));
    assert.deepEqual(errors, [], file);
  }
});
