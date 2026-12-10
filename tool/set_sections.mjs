// Turns Home sections on or off for every phone (config/home). Same as editing the fields in the Firebase console.
// Usage (from tool/): npm run sections -- dictionary=off quiz=off bible=on
import { initializeApp, applicationDefault } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';

const keys = ['dictionary', 'quiz', 'bible'];
const update = {};
for (const arg of process.argv.slice(2)) {
  const [key, value] = arg.split('=');
  if (!keys.includes(key) || !['on', 'off'].includes(value)) {
    console.error(`Bad "${arg}". Use ${keys.join('|')}=on|off`);
    process.exit(1);
  }
  update[key] = value === 'on';
}
initializeApp({ credential: applicationDefault() });
const ref = getFirestore().doc('config/home');
if (Object.keys(update).length) await ref.set(update, { merge: true });
const now = (await ref.get()).data();
console.log(keys.map((k) => `${k}: ${now[k] === false ? 'off' : 'on'}`).join(', '));
