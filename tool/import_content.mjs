// Replaces the dictionary, quiz or New Testament in Firestore with the content of the given file(s).
// Usage (from tool/): npm run import -- dictionary templates/dictionary.csv
//                     npm run import -- quiz templates/quiz.csv
//                     npm run import -- bible nt/*.usfm        (USFM, one or more files)
//                     npm run import -- bible templates/bible-sample.csv
// The file is the master copy: entries not in it are removed from Firestore.
// Nothing is uploaded if anything has a problem.
import { readFileSync } from 'node:fs';
import { initializeApp, applicationDefault } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { readCsv, checkDictionary, groupByLetter, checkQuiz } from './content.mjs';
import { readUsfm, readBibleCsv, checkBible, bibleDocs } from './bible.mjs';

const [kind, ...files] = process.argv.slice(2);
if (!['dictionary', 'quiz', 'bible'].includes(kind) || !files.length) {
  console.error('Usage: npm run import -- dictionary|quiz|bible <file> [more files for bible]');
  process.exit(1);
}

const fail = (errors) => {
  console.error(`Not uploaded. Fix these in ${files.join(', ')}:\n  ${errors.join('\n  ')}`);
  process.exit(1);
};

const docs = {};
let count;
if (kind === 'bible') {
  const text = {};
  const errors = [];
  for (const f of files) (f.toLowerCase().endsWith('.csv') ? readBibleCsv : readUsfm)(readFileSync(f, 'utf8'), text, errors);
  const check = checkBible(text);
  if (errors.length || check.errors.length) fail([...errors, ...check.errors]);
  if (check.missing.length) console.warn(`Note: ${check.missing.length} of 27 books are not in the file(s): ${check.missing.join(' ')}`);
  Object.assign(docs, bibleDocs(text));
  count = Object.keys(docs).length - 1;
} else {
  const rows = readCsv(readFileSync(files[0], 'utf8'));
  const { entries, questions, errors } = kind === 'dictionary' ? checkDictionary(rows) : checkQuiz(rows);
  if (errors.length) fail(errors);
  if (kind === 'dictionary') {
    for (const [letter, list] of Object.entries(groupByLetter(entries))) {
      const size = Buffer.byteLength(JSON.stringify(list));
      // Firestore documents max out at 1 MiB.
      if (size > 900_000) throw new Error(`Letter ${letter} is ${size} bytes, too big for one document`);
      docs[letter] = { entries: list };
    }
  } else {
    questions.forEach((q, i) => (docs[`q${String(i + 1).padStart(4, '0')}`] = q));
  }
  count = (entries ?? questions).length;
}

initializeApp({ credential: applicationDefault() });
const col = getFirestore().collection(kind);
const stale = (await col.listDocuments()).filter((d) => !(d.id in docs));
const writer = getFirestore().bulkWriter();
for (const [id, data] of Object.entries(docs)) writer.set(col.doc(id), data);
for (const d of stale) writer.delete(d);
await writer.close();
console.log(`${kind}: uploaded ${count} ${kind === 'bible' ? 'chapters' : 'rows'} in ${Object.keys(docs).length} documents, removed ${stale.length} old documents.`);
