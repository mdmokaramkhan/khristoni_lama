// Checks dictionary/quiz spreadsheet rows and shapes them for Firestore. No Firebase here, so it can be tested.
import { parse } from 'csv-parse/sync';

export const readCsv = (text) =>
  parse(text, { columns: (h) => h.map((c) => c.trim().toLowerCase()), skip_empty_lines: true, trim: true, bom: true });

// Rows count from 2 because row 1 of the sheet is the header.
const rowNo = (i) => i + 2;

/** Returns { entries, errors }. Entries keep the sheet's text, NFC-normalised. */
export function checkDictionary(rows) {
  const errors = [];
  const seen = new Map();
  const entries = [];
  rows.forEach((r, i) => {
    const word = (r.word ?? '').normalize('NFC');
    const meaning = (r.meaning ?? '').normalize('NFC');
    if (!word || !meaning) return errors.push(`Row ${rowNo(i)}: word and meaning are both required`);
    const key = `${word.toLowerCase()}|${meaning.toLowerCase()}`;
    if (seen.has(key)) return errors.push(`Row ${rowNo(i)}: duplicate of row ${seen.get(key)} (${word})`);
    seen.set(key, rowNo(i));
    entries.push({
      word,
      meaning,
      ...(r.part_of_speech && { partOfSpeech: r.part_of_speech }),
      ...(r.example && { example: r.example.normalize('NFC') }),
    });
  });
  return { entries, errors };
}

/** First letter without accents, A–Z, anything else goes under "#". */
export const letterOf = (word) => {
  const c = word.normalize('NFD').replace(/[̀-ͯ]/g, '')[0]?.toUpperCase() ?? '#';
  return /[A-Z]/.test(c) ? c : '#';
};

/** dictionary/{letter} documents, each { entries: [...] }, so a new install reads ~26 documents, not one per word. */
export function groupByLetter(entries) {
  const groups = {};
  for (const e of entries) (groups[letterOf(e.word)] ??= []).push(e);
  for (const list of Object.values(groups)) list.sort((a, b) => a.word.localeCompare(b.word));
  return groups;
}

const LETTERS = ['A', 'B', 'C', 'D'];

/** Returns { questions, errors }. answer becomes an index 0-3 into options. */
export function checkQuiz(rows) {
  const errors = [];
  const questions = [];
  rows.forEach((r, i) => {
    const options = LETTERS.map((l) => (r[`option_${l.toLowerCase()}`] ?? '').normalize('NFC'));
    const answer = LETTERS.indexOf((r.answer ?? '').toUpperCase());
    const problems = [
      !r.question && 'question is empty',
      options.some((o) => !o) && 'all four options are required',
      answer < 0 && `answer must be A, B, C or D (got "${r.answer ?? ''}")`,
      !r.category && 'category is empty',
    ].filter(Boolean);
    if (problems.length) return errors.push(`Row ${rowNo(i)}: ${problems.join('; ')}`);
    questions.push({
      question: r.question.normalize('NFC'),
      options,
      answer,
      category: r.category,
      ...(r.reference && { reference: r.reference }),
      ...(r.explanation && { explanation: r.explanation.normalize('NFC') }),
    });
  });
  return { questions, errors };
}
