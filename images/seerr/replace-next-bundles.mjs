// Next republishes versionless ncc bundles; route those same entrypoints
// to the fixed, integrity-pinned packages declared in pnpm.packageExtensions.
import { strict as assert } from 'node:assert';
import { renameSync, statSync, writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const fromApp = createRequire(resolve(process.argv[2] || '/app', 'package.json'));
assert.equal(fromApp('next/package.json').version, '16.4.1');
const modules = [
  { name: 'cross-spawn', version: '7.1.0', verify: m => assert.equal(m.sync('node', ['--version']).status, 0) },
  { name: 'tar', version: '7.5.19', verify: m => assert.equal(typeof m.x, 'function') },
];
for (const { name, version, verify } of modules) {
  const request = `next/dist/compiled/${name}`;
  const entry = fromApp.resolve(request);
  assert.ok(statSync(entry).size > 1000, `expected upstream ncc bundle: ${entry}`);
  const fromNext = createRequire(entry);
  assert.equal(fromNext(`${name}/package.json`).version, version);
  // Rename instead of truncating: the original may be hard-linked to pnpm's store.
  const shim = name === 'tar'
    ? "'use strict';\nexports.x = require('tar').x;\nmodule.exports = require('tar');\n"
    : "'use strict';\nmodule.exports = require('cross-spawn');\n";
  writeFileSync(`${entry}.new`, shim, { flag: 'wx' });
  renameSync(`${entry}.new`, entry);
  const forwarded = fromApp(request);
  assert.equal(forwarded, fromNext(name));
  verify(forwarded);
  if (name === 'tar') assert.equal((await import(pathToFileURL(entry))).x, forwarded.x);
}
