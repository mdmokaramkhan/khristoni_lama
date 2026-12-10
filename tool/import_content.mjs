// Replaces the dictionary or the quiz in Firestore with the rows of a CSV file (export your sheet as CSV).
// Usage (from tool/): npm run import -- dictionary templates/dictionary.csv
//                     npm run import -- quiz templates/quiz.csv
// The CSV is the master copy: entries not in the file are removed from Firestore.
// Nothing is uploaded if any row has a problem.
import { readFileSync } from 'node:fs';
import { initializeApp, applicationDefault } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { readCsv, checkDictionary, groupByLetter, checkQuiz } from './content.mjs';

const [kind, file] = process.argv.slice(2);
if (!['dictionary', 'quiz'].includes(kind) || !file) {
  console.error('Usage: npm run import -- dictionary|quiz <file.csv>');
  process.exit(1);
}

const rows = readCsv(readFileSync(file, 'utf8'));
const { entries, questions, errors } = kind === 'dictionary' ? checkDictionary(rows) : checkQuiz(rows);
if (errors.length) {
  console.error(`Not uploaded. Fix these rows in ${file}:\n  ${errors.join('\n  ')}`);
  process.exit(1);
}

const docs = {};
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

initializeApp({ credential: applicationDefault() });
const col = getFirestore().collection(kind);
const stale = (await col.listDocuments()).filter((d) => !(d.id in docs));
const writer = getFirestore().bulkWriter();
for (const [id, data] of Object.entries(docs)) writer.set(col.doc(id), data);
for (const d of stale) writer.delete(d);
await writer.close();
console.log(`${kind}: uploaded ${entries?.length ?? questions.length} rows in ${Object.keys(docs).length} documents, removed ${stale.length} old documents.`);
