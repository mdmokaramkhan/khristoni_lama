import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { readUsfm, readBibleCsv, checkBible, bibleDocs } from './bible.mjs';

const USFM = String.raw`\id MAT Sample
\h Mathiu
\toc1 The Gospel of Matthew
\mt1 Matthew
\c 1
\s1 A heading that is not verse text
\p
\v 1 First \w verse|lemma="x"\w* text.\f + \fr 1:1 \ft A footnote.\f*
\v 2 Second verse
\q1 continues on a poetry line.
\v 3-4 Combined verses.
\c 2
\p
\v 1 Chapter two.
`;

test('USFM: verses, joined lines, ranges; headings, footnotes and word markers dropped', () => {
  const { text, errors } = readUsfm(USFM);
  assert.deepEqual(errors, []);
  assert.equal(text.MAT.name, 'Mathiu');
  assert.deepEqual(text.MAT.chapters[1], [
    { v: '1', t: 'First verse text.' },
    { v: '2', t: 'Second verse continues on a poetry line.' },
    { v: '3-4', t: 'Combined verses.' },
  ]);
  assert.deepEqual(checkBible(text).errors, []);
});

test('checks report gaps, repeats, empty verses and missing books', () => {
  const { text } = readBibleCsv('book,chapter,verse,text\nMRK,1,1,a\nMRK,1,3,b\nMRK,1,3,c\nMRK,1,4,\nMRK,3,1,d\nXYZ,1,1,e\n');
  const { errors, missing } = checkBible(text);
  assert.deepEqual(errors, [
    'MRK: chapter 2 is missing (found 3)',
    'MRK 1:3: expected verse 2',
    'MRK 1:3: expected verse 4',
    'MRK 1:4: verse text is empty',
  ]);
  assert.equal(missing.length, 26);
  assert.match(readBibleCsv('book,chapter,verse,text\nXYZ,1,1,e\n').errors[0], /XYZ" is not a New Testament book/);
});

test('documents: index in New Testament order plus one per chapter', () => {
  const { text } = readBibleCsv('book,chapter,verse,text\nJHN,1,1,j\nMAT,1,1,m\nMAT,2,1,m2\n');
  const docs = bibleDocs(text);
  assert.deepEqual(docs._index.books, [{ code: 'MAT', name: 'Matthew', chapters: 2 }, { code: 'JHN', name: 'John', chapters: 1 }]);
  assert.deepEqual(docs.MAT_2, { book: 'MAT', chapter: 2, verses: [{ v: '1', t: 'm2' }] });
});

test('the shipped sample passes the checks', () => {
  const { text, errors } = readBibleCsv(readFileSync(new URL('templates/bible-sample.csv', import.meta.url), 'utf8'));
  assert.deepEqual([...errors, ...checkBible(text).errors], []);
});
