// Reads New Testament text (USFM or CSV) and checks it before upload. No Firebase here, so it can be tested.
import { readCsv } from './content.mjs';

// USFM book codes in New Testament order. Names are placeholders: replace with the Kokborok names,
// or leave them, because a USFM file's own \h header name is used when present.
export const BOOKS = [
  ['MAT', 'Matthew'], ['MRK', 'Mark'], ['LUK', 'Luke'], ['JHN', 'John'], ['ACT', 'Acts'],
  ['ROM', 'Romans'], ['1CO', '1 Corinthians'], ['2CO', '2 Corinthians'], ['GAL', 'Galatians'],
  ['EPH', 'Ephesians'], ['PHP', 'Philippians'], ['COL', 'Colossians'], ['1TH', '1 Thessalonians'],
  ['2TH', '2 Thessalonians'], ['1TI', '1 Timothy'], ['2TI', '2 Timothy'], ['TIT', 'Titus'],
  ['PHM', 'Philemon'], ['HEB', 'Hebrews'], ['JAS', 'James'], ['1PE', '1 Peter'], ['2PE', '2 Peter'],
  ['1JN', '1 John'], ['2JN', '2 John'], ['3JN', '3 John'], ['JUD', 'Jude'], ['REV', 'Revelation'],
];
const ORDER = new Map(BOOKS.map(([code], i) => [code, i]));

/** Adds one verse to text = { CODE: { name?, chapters: { 1: [{ v: '1', t }] } } }. */
function addVerse(text, book, chapter, v, t, where, errors) {
  if (!ORDER.has(book)) return errors.push(`${where}: "${book}" is not a New Testament book code`);
  const b = (text[book] ??= { chapters: {} });
  (b.chapters[chapter] ??= []).push({ v: String(v), t: t.normalize('NFC').replace(/\s+/g, ' ').trim() });
}

const HEADINGS = /^(s|ms|mr|r|d|mt|mte|toc|rem|ide|cl|cp|ca|va|vp|imt|is|ip|ipr|io|iot|ie|sp|qa|sts|usfm|periph|restore)\d*$/;

/** USFM: \id MAT, \h Name, \c 1, \v 1 text. Footnotes, cross references and other markers are dropped. */
export function readUsfm(source, text = {}, errors = []) {
  const clean = source
    .replace(/\\(f|fe|x)\s[\s\S]*?\\\1\*/g, '') // footnotes and cross references
    .replace(/\\(\+?\w+)\s([^\\|]*)\|[^\\]*\\\1\*/g, '$2') // \w word|lemma\w* -> word
    .replace(/\\\+?\w+\*/g, ''); // closing character markers
  let book, chapter, verse;
  for (const m of clean.matchAll(/\\(\w+)\s*([^\\]*)/g)) {
    const [, tag, rest] = m;
    if (tag === 'id') book = rest.trim().split(/\s/)[0].toUpperCase();
    else if (tag === 'h' && book) (text[book] ??= { chapters: {} }).name = rest.trim().normalize('NFC');
    else if (tag === 'c') [chapter, verse] = [Number(rest.trim()), undefined];
    else if (tag === 'v') {
      const [, num, t] = rest.match(/^(\d+(?:-\d+)?)\s*([\s\S]*)$/) ?? [];
      if (!num) { errors.push(`${book} ${chapter}: bad verse marker "\\v ${rest.slice(0, 20)}"`); continue; }
      addVerse(text, book, chapter, num, t, `${book} ${chapter}:${num}`, errors);
      verse = text[book]?.chapters[chapter]?.at(-1);
    } else if (HEADINGS.test(tag)) continue; // section titles, introductions, remarks are not verse text
    else if (verse && rest.trim()) verse.t =`${verse.t} ${rest.replace(/\s+/g, ' ').trim()}`.trim(); // \p, \q1 … continue the verse
  }
  return { text, errors };
}

/** CSV with columns book,chapter,verse,text (book = USFM code like MAT). */
export function readBibleCsv(source, text = {}, errors = []) {
  readCsv(source).forEach((r, i) =>
    addVerse(text, (r.book ?? '').toUpperCase(), Number(r.chapter), r.verse, r.text ?? '', `Row ${i + 2}`, errors));
  return { text, errors };
}

const range = (v) => v.split('-').map(Number);

/** Chapters and verses must run 1, 2, 3 … with no gaps, repeats or empty text. Returns problems and missing books. */
export function checkBible(text) {
  const errors = [];
  for (const [code, { chapters }] of Object.entries(text)) {
    const nums = Object.keys(chapters).map(Number).sort((a, b) => a - b);
    nums.forEach((c, i) => c !== i + 1 && errors.push(`${code}: chapter ${i + 1} is missing (found ${c})`));
    for (const c of nums) {
      let expected = 1;
      for (const { v, t } of chapters[c]) {
        const [from, to = from] = range(v);
        if (from !== expected) errors.push(`${code} ${c}:${v}: expected verse ${expected}`);
        if (!t) errors.push(`${code} ${c}:${v}: verse text is empty`);
        expected = to + 1;
      }
    }
  }
  const missing = BOOKS.map(([code]) => code).filter((code) => !text[code]);
  return { errors, missing };
}

/** Firestore documents: bible/_index plus bible/{CODE}_{chapter} = { book, chapter, verses: [{ v, t }] }. */
export function bibleDocs(text) {
  const books = Object.keys(text).sort((a, b) => ORDER.get(a) - ORDER.get(b));
  const docs = {
    _index: {
      books: books.map((code) => ({
        code,
        name: text[code].name ?? BOOKS[ORDER.get(code)][1],
        chapters: Object.keys(text[code].chapters).length,
      })),
    },
  };
  for (const code of books) {
    for (const [c, verses] of Object.entries(text[code].chapters)) docs[`${code}_${c}`] = { book: code, chapter: Number(c), verses };
  }
  return docs;
}
