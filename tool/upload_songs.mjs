// Uploads assets/songs.json to Firestore as songs/{number}.
// Needs a service-account key (Firebase console > Project settings > Service accounts).
// Keep the key OUTSIDE this project folder and never commit it.
//
// Usage (from tool/): npm install, then save the key as ~/keys/khristoni-lama-adminsdk.json and run
//   npm run upload
// Re-running overwrites songs with the same number, so edits made in the console are lost.
import { readFileSync } from 'node:fs';
import { initializeApp, applicationDefault } from 'firebase-admin/app';
import { getFirestore, FieldValue } from 'firebase-admin/firestore';

const songs = JSON.parse(readFileSync(new URL('../assets/songs.json', import.meta.url), 'utf8'));
initializeApp({ credential: applicationDefault() });
const db = getFirestore();

const batch = db.batch(); // 231 writes fit in one batch (limit 500)
for (const s of songs) {
  batch.set(db.doc(`songs/${s.number}`), { ...s, updatedAt: FieldValue.serverTimestamp() });
}
batch.set(db.doc('config/home'), {
  verseText: 'Nnang kaiha bai kaiha bajumoni poto, dormoni poto, akhe Pholani rchahmung rchahlaidi, akhe mkha wo poto bânangye Isor sing rchahdi.',
  verseRef: 'Ephesians 5:19',
}, { merge: true });
await batch.commit();
console.log(`Uploaded ${songs.length} songs and config/home.`);
