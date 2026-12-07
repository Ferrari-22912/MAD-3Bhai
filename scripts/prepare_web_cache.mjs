import { createHash } from 'node:crypto';
import { readdir, readFile, stat, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const projectRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const outputRoot = path.join(projectRoot, 'build', 'web');
const manifestName = 'precache-manifest.json';
const workerName = 'recipe_bhai_service_worker.js';

async function walk(directory) {
  const entries = await readdir(directory, { withFileTypes: true });
  const files = [];
  for (const entry of entries) {
    const fullPath = path.join(directory, entry.name);
    if (entry.isDirectory()) {
      files.push(...await walk(fullPath));
    } else if (entry.isFile() && entry.name !== manifestName && entry.name !== workerName) {
      files.push(fullPath);
    }
  }
  return files;
}

const outputFiles = (await walk(outputRoot)).sort();
const hash = createHash('sha256');
const urls = [];
for (const fullPath of outputFiles) {
  const relativePath = path.relative(outputRoot, fullPath).split(path.sep).join('/');
  urls.push(`/${relativePath}`);
  hash.update(relativePath);
  hash.update(await readFile(fullPath));
}

const buildId = hash.digest('hex').slice(0, 20);
const manifest = { buildId, files: urls };
await writeFile(
  path.join(outputRoot, manifestName),
  `${JSON.stringify(manifest)}\n`,
);

const workerTemplate = await readFile(
  path.join(projectRoot, 'web', workerName),
  'utf8',
);
const worker = workerTemplate
  .replaceAll('__BUILD_ID__', buildId)
  .replace('__PRECACHE_URLS__', JSON.stringify(urls));
await writeFile(path.join(outputRoot, workerName), worker);

console.log(`Prepared offline cache ${buildId} for ${urls.length} web assets.`);
