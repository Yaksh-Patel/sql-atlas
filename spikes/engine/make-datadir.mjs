// Build step candidate: dump a fresh, empty PGlite data dir once, ship it, skip initdb in the browser.
import { PGlite } from '@electric-sql/pglite'; import fs from 'node:fs';
const db = new PGlite(); await db.waitReady;
const blob = await db.dumpDataDir('gzip');
fs.mkdirSync('public', { recursive: true });
fs.writeFileSync('public/base-datadir.tgz', Buffer.from(await blob.arrayBuffer()));
console.log('base-datadir.tgz', (blob.size / 1e6).toFixed(2), 'MB');
await db.close();
