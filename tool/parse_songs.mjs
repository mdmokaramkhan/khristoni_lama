// Turns the songbook text (from pdf_to_text.swift) into assets/songs.json.
// Usage: node tool/parse_songs.mjs songs.txt > assets/songs.json
import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';

const MARK = '[\u0300-\u036f]';
const raw = readFileSync(process.argv[2], 'utf8').normalize('NFC');

// Words the PDF already encodes correctly (e.g. "âni", "tháng") are the vocabulary
// used to decide whether a split accent like "a ̂ ni" was one word or two.
const vocab = new Set(
  raw.split(/\s+/).filter((w) => /[^\x00-\x7f]/.test(w) && !new RegExp(MARK).test(w))
    .map((w) => w.toLowerCase().replace(/[^\p{L}]/gu, '')),
);

export function fixText(text) {
  return text
    .normalize('NFC')
    // "a ̂ ni" -> "âni" when that word exists elsewhere in the book, else "â ni"
    // (the right-hand word is only looked at, not consumed, so "utu ̂ utu ̂" fixes both)
    .replace(new RegExp(`(\\p{L}+)\\s*(${MARK})( ?)(?=(\\p{L}*))`, 'gu'), (_, left, mark, space, right) => {
      const joined = (left + mark).normalize('NFC');
      return right && vocab.has((joined + right).toLowerCase()) ? joined : joined + space;
    })
    .replace(/ +([,.;:!?])/g, '$1') // "hâ ." -> "hâ."
    .replace(/^(\d+) \./gm, '$1.') // "2 . Verse" -> "2. Verse"
    .replace(/^Kcha\b[\s:\-]*/gm, 'Kcha:- ') // chorus labels come in 4 spellings
    .replace(/[ \t]+$/gm, '');
}

const pages = raw.split(/^--- page \d+\n/m).slice(1);
const songs = pages.map((page) => {
  const lines = fixText(page).split('\n').map((l) => l.trim()).filter(Boolean);
  const m = lines[0].match(/^(\d+)\.\s*(.+?)\.?$/);
  assert.ok(m, `Page without song header: ${lines[0]}`);
  // Blank line before each verse number or chorus so stanzas are easy to edit in the console.
  const lyrics = lines.slice(1).join('\n').replace(/\n(?=\d+\.\s|Kcha:-)/g, '\n\n');
  return { number: Number(m[1]), title: m[2].trim(), lyrics };
});

// Self-check: every song 1..N present once, none empty.
songs.forEach((s, i) => {
  assert.equal(s.number, i + 1, `Expected song ${i + 1}, got ${s.number}`);
  assert.ok(s.title && s.lyrics.length > 20, `Song ${s.number} looks empty`);
});
const leftover = songs.filter((s) => new RegExp(MARK).test(s.lyrics + s.title)).map((s) => s.number);
console.error(`${songs.length} songs parsed. Songs with unjoined accents: ${leftover.join(', ') || 'none'}`);

process.stdout.write(JSON.stringify(songs, null, 1) + '\n');
