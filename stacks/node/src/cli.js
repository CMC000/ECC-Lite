#!/usr/bin/env node
// Entry point: wires argv to functions. Keep logic in small modules that tests import directly.
import { realpathSync } from 'node:fs';
import { pathToFileURL } from 'node:url';

export function main(argv) {
  if (argv.length === 0 || argv.includes('--help')) {
    return { code: 0, out: 'usage: {{PROJECT_SLUG}} [--help]' };
  }
  return { code: 2, out: `unknown arguments: ${argv.join(' ')}` };
}

const isEntry = process.argv[1] && import.meta.url === pathToFileURL(realpathSync(process.argv[1])).href;
if (isEntry) {
  const { code, out } = main(process.argv.slice(2));
  (code === 0 ? console.log : console.error)(out);
  process.exitCode = code;
}
