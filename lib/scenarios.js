// Scenariusz to katalog w scenarios/. Tu go czytamy i sprawdzamy rozwiązanie.
const fs = require('node:fs');
const path = require('node:path');
const machines = require('./machines');

const ROOT = path.join(__dirname, '..', 'scenarios');

function loadAll() {
  const map = new Map();
  for (const name of fs.readdirSync(ROOT).sort()) {
    const dir = path.join(ROOT, name);
    const file = path.join(dir, 'scenario.json');
    if (!fs.existsSync(file)) continue;
    const meta = JSON.parse(fs.readFileSync(file, 'utf8'));
    if (!/^\d+\.\d+$/.test(meta.id)) throw new Error(`${file}: pole id musi wyglądać jak "2.1".`);
    map.set(meta.id, { ...meta, dir });
  }
  return map;
}

const read = (sc, file) => fs.readFileSync(path.join(sc.dir, file), 'utf8').replace(/\r\n/g, '\n');
const hints = (sc) => JSON.parse(read(sc, 'hints.json'));

async function checkOnce(sc, suffix) {
  const part = async (file, host) => {
    const r = await machines.runScript(sc, read(sc, file), suffix, host);
    const lines = r.out.split('\n').map((l) => l.match(/^(ok|nie)\t(.+)$/)).filter(Boolean)
      .map(([, state, text]) => ({ ok: state === 'ok', text }));
    if (r.code !== 0 || !lines.length) throw new Error('Test nie doszedł do końca. Spróbuj jeszcze raz albo zresetuj maszynę.');
    return lines;
  };
  // Najpierw sam serwer, potem widok z drugich komputerów.
  const own = await part('check.sh');
  const outside = (sc.klienci || []).filter((h) => fs.existsSync(path.join(sc.dir, `check-${h}.sh`)));
  return [...own, ...(await Promise.all(outside.map((h) => part(`check-${h}.sh`, h)))).flat()];
}

// Najpierw stan bieżący, a jeśli jest dobry i zadanie tego wymaga, także po restarcie.
async function check(sc, suffix) {
  const now = await checkOnce(sc, suffix);
  if (!sc.restart || now.some((l) => !l.ok)) return { passed: now.every((l) => l.ok), restarted: false, lines: now };
  await machines.restart(sc, suffix);
  const after = (await checkOnce(sc, suffix)).map((l) => ({ ...l, text: `Po restarcie: ${l.text}` }));
  return { passed: after.every((l) => l.ok), restarted: true, lines: [...now, ...after] };
}

module.exports = { loadAll, read, hints, check };
