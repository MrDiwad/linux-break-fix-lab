// Postęp i notatki w jednym pliku JSON na dysku.
const fs = require('node:fs');
const path = require('node:path');

const FILE = process.env.POLIGON_DATA || path.join(__dirname, '..', 'data', 'postep.json');
const REVIEW_DAYS = 4;
const NOTE_FIELDS = ['podejrzenia', 'sprawdzone', 'wynik'];

let data = fs.existsSync(FILE) ? JSON.parse(fs.readFileSync(FILE, 'utf8')) : {};

function save() {
  fs.mkdirSync(path.dirname(FILE), { recursive: true });
  // Zapis przez plik tymczasowy, żeby awaria nie zostawiła połowy pliku.
  fs.writeFileSync(`${FILE}.tmp`, JSON.stringify(data, null, 2));
  fs.renameSync(`${FILE}.tmp`, FILE);
}

const entry = (id) => (data[id] ||= { attempts: [], notes: {} });
const current = (id) => data[id]?.attempts.at(-1);

function begin(id) {
  const e = entry(id);
  const last = e.attempts.at(-1);
  if (last && !last.result) return;
  e.attempts.push({ startedAt: new Date().toISOString(), hints: 0, checks: 0 });
  save();
}

function finish(id, result) {
  const a = current(id);
  if (!a || a.result) return;
  Object.assign(a, { result, finishedAt: new Date().toISOString() });
  save();
}

function addCheck(id, passed) {
  const a = current(id);
  if (!a || a.result) return;
  a.checks += 1;
  save();
  if (passed) finish(id, 'zaliczone');
}

function addHint(id, max) {
  const a = current(id);
  if (!a || a.result || a.hints >= max) return;
  a.hints += 1;
  save();
}

function setNotes(id, notes) {
  const e = entry(id);
  for (const f of NOTE_FIELDS) if (typeof notes[f] === 'string') e.notes[f] = notes[f].slice(0, 20000);
  save();
}

function view(id) {
  const e = data[id] || { attempts: [], notes: {} };
  const a = e.attempts.at(-1);
  const done = e.attempts.filter((x) => x.result).at(-1);
  let reviewAt = null;
  if (done && (done.hints > 0 || done.result === 'poddane')) {
    reviewAt = new Date(new Date(done.finishedAt).getTime() + REVIEW_DAYS * 864e5).toISOString();
  }
  return {
    hints: a?.hints || 0, checks: a?.checks || 0,
    result: a?.result || null, started: Boolean(a),
    lastResult: done?.result || null, lastHints: done?.hints || 0,
    reviewAt, due: Boolean(reviewAt && new Date(reviewAt) <= new Date()),
    notes: e.notes,
  };
}

module.exports = { begin, finish, addCheck, addHint, setNotes, view, NOTE_FIELDS };
