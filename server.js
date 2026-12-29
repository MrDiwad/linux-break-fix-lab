// Poligon: serwer lokalny. Słucha tylko na 127.0.0.1.
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const { WebSocketServer } = require('ws');
const machines = require('./lib/machines');
const scenarios = require('./lib/scenarios');
const progress = require('./lib/progress');

const HOST = '127.0.0.1';
const PORT = Number(process.env.PORT || 4242);
const HOSTS = new Set([`127.0.0.1:${PORT}`, `localhost:${PORT}`]);
const ORIGINS = new Set([...HOSTS].map((h) => `http://${h}`));

const all = scenarios.loadAll();
const program = JSON.parse(fs.readFileSync(path.join(__dirname, 'program.json'), 'utf8'));

const TYPES = { '.html': 'text/html; charset=utf-8', '.css': 'text/css', '.js': 'text/javascript', '.woff2': 'font/woff2', '.woff': 'font/woff', '.svg': 'image/svg+xml' };
const STATIC = [
  ['/vendor/xterm/', path.join(__dirname, 'node_modules/@xterm/xterm')],
  ['/vendor/fit/', path.join(__dirname, 'node_modules/@xterm/addon-fit')],
  ['/vendor/fonts/', path.join(__dirname, 'node_modules/@fontsource')],
  ['/', path.join(__dirname, 'public')],
];
const CSP = "default-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; frame-ancestors 'none'; base-uri 'none'; form-action 'none'";

class HttpError extends Error { constructor(code, msg) { super(msg); this.code = code; } }

const busy = new Map(); // id -> co się właśnie dzieje z maszyną

async function exclusive(id, what, fn) {
  if (busy.has(id)) throw new HttpError(409, 'Maszyna jest zajęta. Poczekaj, aż skończy.');
  busy.set(id, what);
  try { return await fn(); } finally { busy.delete(id); }
}

const META = ['id', 'nazwa', 'typ', 'temat', 'poziom', 'czas'];
const pick = (o) => Object.fromEntries(META.map((k) => [k, o[k]]));

function programView() {
  const sections = program.map((s) => ({ ...s, zadania: s.zadania.map((z) => ({ ...z })) }));
  for (const sc of all.values()) {
    const section = sections.find((s) => String(s.nr) === sc.id.split('.')[0]);
    if (!section) continue;
    const item = { ...pick(sc), host: sc.host, gotowe: true, postep: summary(sc.id), stan: busy.get(sc.id) || null };
    const i = section.zadania.findIndex((z) => z.id === sc.id);
    if (i >= 0) section.zadania[i] = item; else section.zadania.push(item);
  }
  return sections;
}

function summary(id) {
  const { notes, ...rest } = progress.view(id);
  return rest;
}

async function detail(sc) {
  const p = progress.view(sc.id);
  const hints = scenarios.hints(sc);
  return {
    ...pick(sc), host: sc.host, restart: Boolean(sc.restart),
    zgloszenie: scenarios.read(sc, 'ticket.md'),
    podpowiedzi: hints.slice(0, p.hints), ilePodpowiedzi: hints.length,
    omowienie: p.result ? scenarios.read(sc, 'review.md') : null,
    postep: p, maszyna: await machines.status(sc), zajeta: busy.get(sc.id) || null,
  };
}

const actions = {
  start: (sc) => exclusive(sc.id, 'wstaje', async () => {
    const st = await machines.status(sc);
    if (st === 'brak') await machines.create(sc);
    if (st === 'zatrzymana') await machines.resume(sc);
    if (st !== 'dziala') progress.begin(sc.id);
  }),
  reset: (sc) => exclusive(sc.id, 'wstaje', () => machines.create(sc)),
  zakoncz: (sc) => exclusive(sc.id, 'gasnie', () => machines.remove(sc)),
  sprawdz: (sc) => exclusive(sc.id, 'sprawdzanie', async () => {
    if (await machines.status(sc) !== 'dziala') throw new HttpError(409, 'Najpierw uruchom maszynę.');
    const test = await scenarios.check(sc);
    progress.addCheck(sc.id, test.passed);
    return { test };
  }),
  podpowiedz: async (sc) => progress.addHint(sc.id, scenarios.hints(sc).length),
  poddaje: async (sc) => progress.finish(sc.id, 'poddane'),
  notatki: async (sc, body) => progress.setNotes(sc.id, body),
};

function readBody(req) {
  return new Promise((resolve, reject) => {
    let s = '';
    req.on('data', (d) => { s += d; if (s.length > 200000) { reject(new HttpError(413, 'Za dużo danych.')); req.destroy(); } });
    req.on('end', () => { try { resolve(s ? JSON.parse(s) : {}); } catch { reject(new HttpError(400, 'Błędny JSON.')); } });
    req.on('error', reject);
  });
}

function exportMarkdown() {
  const titles = { podejrzenia: 'Co podejrzewałem', sprawdzone: 'Co sprawdziłem', wynik: 'Co się okazało' };
  const out = ['# Notatki z poligonu', ''];
  for (const sc of all.values()) {
    const p = progress.view(sc.id);
    if (!p.started && !Object.values(p.notes).some(Boolean)) continue;
    const res = p.lastResult ? `${p.lastResult}, podpowiedzi: ${p.lastHints}` : 'w toku';
    out.push(`## ${sc.id} ${sc.nazwa}`, '', `Temat: ${sc.temat}. Poziom: ${sc.poziom}. Wynik: ${res}.`, '');
    for (const f of progress.NOTE_FIELDS) if (p.notes[f]?.trim()) out.push(`### ${titles[f]}`, '', p.notes[f].trim(), '');
  }
  return out.join('\n');
}

async function api(req, res, url) {
  const json = (code, body) => res.writeHead(code, { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store' }).end(JSON.stringify(body));
  try {
    if (req.method === 'GET' && url === '/api/program') return json(200, { dzialy: programView(), problem: await machines.dockerProblem() });
    if (req.method === 'GET' && url === '/api/notatki.md') {
      return res.writeHead(200, { 'Content-Type': 'text/markdown; charset=utf-8', 'Content-Disposition': 'attachment; filename="notatki-poligon.md"' }).end(exportMarkdown());
    }
    const m = url.match(/^\/api\/scenariusz\/(\d+\.\d+)(?:\/([a-z]+))?$/);
    const sc = m && all.get(m[1]);
    if (!sc) throw new HttpError(404, 'Nie ma takiego scenariusza.');
    if (req.method === 'GET' && !m[2]) {
      const problem = await machines.dockerProblem();
      if (problem) throw new HttpError(503, problem);
      return json(200, await detail(sc));
    }
    if (req.method !== 'POST' || !Object.hasOwn(actions, m[2] || '')) throw new HttpError(405, 'Nieobsługiwane żądanie.');
    if (!ORIGINS.has(req.headers.origin)) throw new HttpError(403, 'Obce źródło żądania.');
    const extra = await actions[m[2]](sc, await readBody(req));
    json(200, { ...(await detail(sc)), ...extra });
  } catch (e) {
    if (!(e instanceof HttpError)) console.error(e.message);
    json(e.code >= 400 && e.code < 600 ? e.code : 500, { blad: e.message });
  }
}

function serveFile(res, url) {
  const [prefix, root] = STATIC.find(([p]) => url.startsWith(p));
  let rel;
  try { rel = decodeURIComponent(url.slice(prefix.length)) || 'index.html'; } catch { return res.writeHead(400).end(); }
  const file = path.resolve(root, rel);
  if (!file.startsWith(root + path.sep) || !TYPES[path.extname(file)]) return res.writeHead(404).end();
  fs.readFile(file, (err, buf) => {
    if (err) return res.writeHead(404).end();
    res.writeHead(200, { 'Content-Type': TYPES[path.extname(file)], 'Content-Security-Policy': CSP, 'X-Content-Type-Options': 'nosniff', 'Cache-Control': 'no-cache' }).end(buf);
  });
}

const server = http.createServer((req, res) => {
  if (!HOSTS.has(req.headers.host)) return res.writeHead(403).end(); // DNS rebinding
  const url = req.url.split('?')[0];
  if (url.startsWith('/api/')) return api(req, res, url);
  if (req.method !== 'GET') return res.writeHead(405).end();
  serveFile(res, url);
});

const wss = new WebSocketServer({ noServer: true, maxPayload: 1 << 20 });

server.on('upgrade', (req, socket, head) => {
  socket.on('error', () => {});
  const m = req.url.match(/^\/terminal\/(\d+\.\d+)$/);
  const sc = m && all.get(m[1]);
  if (!sc || !HOSTS.has(req.headers.host) || !ORIGINS.has(req.headers.origin)) {
    return socket.end('HTTP/1.1 403 Forbidden\r\nConnection: close\r\n\r\n');
  }
  wss.handleUpgrade(req, socket, head, (ws) => openTerminal(ws, sc));
});

async function openTerminal(ws, sc) {
  ws.on('error', () => {});
  try {
    const { exec, tty, close } = await machines.openShell(sc);
    if (ws.readyState !== ws.OPEN) return close();
    tty.on('end', () => ws.close());
    tty.on('error', () => ws.close());
    ws.on('close', close);
    // Dane binarne to klawisze, tekst to rozmiar okna.
    ws.on('message', (data, isBinary) => {
      if (isBinary) return tty.write(data);
      try {
        const { cols, rows } = JSON.parse(data);
        if (cols > 0 && rows > 0) exec.resize({ w: cols, h: rows }).catch(() => {});
      } catch { /* zły komunikat ignorujemy */ }
    });
    ws.send('{"gotowy":true}');
    tty.on('data', (d) => ws.readyState === ws.OPEN && ws.send(d));
    tty.resume();
  } catch {
    ws.close(1011, 'terminal');
  }
}

server.on('error', (e) => {
  console.error(e.code === 'EADDRINUSE'
    ? `Port ${PORT} jest zajęty. Poligon pewnie już działa: http://${HOST}:${PORT}\nInny port ustawisz zmienną PORT.`
    : e.message);
  process.exit(1);
});

server.listen(PORT, HOST, async () => {
  console.log(`Poligon działa: http://${HOST}:${PORT}\nZatrzymasz go przez Ctrl+C.`);
  const problem = await machines.dockerProblem();
  if (problem) return console.log(problem);
  // Powłoki, których poprzedni serwer nie zdążył zamknąć.
  for (const sc of all.values()) {
    if (await machines.status(sc) === 'dziala') await machines.run(sc, ['pkill', '-HUP', '-u', 'dawid', '-f', '^bash -l$']).catch(() => {});
  }
  machines.ensureNetBase().then(() => console.log('Obraz maszyn gotowy.'), (e) => console.error(e.message));
});
