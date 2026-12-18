// Copies the Flutter web build into public/buyer-app so the React page can
// serve it. Run after `flutter build web`; `npm run buyer:build` does both.
import { cpSync, existsSync, rmSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const from = resolve(root, '../gofeira/build/web');
const to = resolve(root, 'public/buyer-app');

if (!existsSync(from)) {
  console.error(`Flutter build not found at ${from}. Run flutter build web first.`);
  process.exit(1);
}
rmSync(to, { recursive: true, force: true });
cpSync(from, to, { recursive: true });
console.log(`Copied buyer app to ${to}`);
