const fs = require('node:fs');
const path = require('node:path');

// The staging server runs from the Docker image, which holds only the files that
// Dockerfile copies and .dockerignore lets in. CI runs from the whole repository,
// so a file missing from the image would first be noticed when the server starts.
const REPO = path.join(__dirname, '..', '..');
const read = (name) => fs.readFileSync(path.join(REPO, name), 'utf8').split('\n').map((line) => line.trim());

// Every file the given ones load with a relative require, themselves included.
function loadedFrom(entries) {
  const found = new Set();
  const visit = (file) => {
    if (found.has(file)) return;
    found.add(file);
    if (!file.endsWith('.js')) return;
    for (const [, name] of fs.readFileSync(file, 'utf8').matchAll(/require\('(\.[^']+)'\)/g)) {
      visit(require.resolve(path.resolve(path.dirname(file), name)));
    }
  };
  for (const entry of entries) visit(path.join(REPO, entry));
  return [...found].map((file) => path.relative(REPO, file).split(path.sep).join('/'));
}

// Whether a COPY source or a .dockerignore line, with its * wildcards, includes the file.
function covers(source, file) {
  const pattern = source.replace(/(\/\*\*|\/)$/, '').split('*')
    .map((part) => part.replace(/[.+?^${}()|[\]\\]/g, '\\$&')).join('[^/]*');
  return new RegExp(`^${pattern}(/|$)`).test(file);
}

test('the Docker image has every file the server and its start commands load', () => {
  const files = loadedFrom(['api/src/server.js', 'db/seeds/clinical-rules.js']);
  expect(files).toContain('clinical-rules/clinical-rules.json');

  const dockerfile = read('Dockerfile');
  const server = dockerfile.slice(dockerfile.findLastIndex((line) => line.startsWith('FROM ')));
  const copied = server.filter((line) => line.startsWith('COPY ') && !line.includes('--from='))
    .flatMap((line) => line.split(/\s+/).slice(1, -1).filter((part) => !part.startsWith('--')));
  // "!folder/" only opens the folder; its files need "!folder/**" or their own line.
  const allowed = read('.dockerignore').filter((line) => line.startsWith('!') && !line.endsWith('/')).map((line) => line.slice(1));

  expect(files.filter((file) => !copied.some((source) => covers(source, file)))).toEqual([]);
  expect(files.filter((file) => !allowed.some((source) => covers(source, file)))).toEqual([]);
});
