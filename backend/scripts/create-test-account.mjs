import { randomBytes, randomUUID, scrypt } from 'node:crypto';
import { promisify } from 'node:util';
import { createApp } from '../src/app.mjs';

// Explicit setup only. This script is never called by server startup or the app.
// Supply the password locally in RAWQ_TEST_PASSWORD; do not commit it or print it.
const args = process.argv.slice(2);
const username = args[args.indexOf('--username') + 1];
const password = process.env.RAWQ_TEST_PASSWORD;
if (!args.includes('--username') || !/^[A-Za-z][A-Za-z0-9_]{2,31}$/.test(username || '')) {
  throw new Error('Use --username with 3–32 ASCII letters, numbers or underscores.');
}
if (typeof password !== 'string' || password.length < 8 || password.length > 128) {
  throw new Error('Set RAWQ_TEST_PASSWORD locally (8–128 characters for this explicit test-account setup).');
}
if (process.env.NODE_ENV === 'production' && process.env.RAWQ_ALLOW_TEST_ACCOUNT !== '1') {
  throw new Error('Production test-account creation requires explicit RAWQ_ALLOW_TEST_ACCOUNT=1.');
}
const app = createApp({ dbPath: process.env.DATABASE_PATH || 'data/rawq.sqlite' });
try {
  const found = app.db.prepare('SELECT id FROM users WHERE lower(username)=?').get(username.toLowerCase());
  if (found) throw new Error('That username already exists. No existing password or account was changed.');
  const salt = randomBytes(16).toString('hex');
  const hash = (await promisify(scrypt)(password, salt, 64)).toString('hex');
  // The app has no email-delivery feature. The reserved .invalid alias cannot contact anyone.
  const email = `${username.toLowerCase()}@test.rawq.invalid`;
  app.db.prepare('INSERT INTO users(id,name,email,password_hash,username) VALUES(?,?,?,?,?)')
    .run(randomUUID(), username, email, `${salt}:${hash}`, username);
  console.log(`Created real backend account: ${username}. No properties or bookings were added.`);
} finally {
  app.db.close();
}
