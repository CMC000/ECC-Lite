import { test } from 'node:test';
import assert from 'node:assert/strict';
import { main } from '../src/cli.js';

test('--help prints usage and exits 0', () => {
  const r = main(['--help']);
  assert.equal(r.code, 0);
  assert.match(r.out, /usage/);
});

test('unknown arguments exit with code 2', () => {
  assert.equal(main(['--nope']).code, 2);
});
