const app = document.getElementById('app');

// Mały pomocnik do budowania DOM. Tekst zawsze trafia do textContent.
function h(tag, props = {}, ...kids) {
  const el = document.createElement(tag);
  for (const [k, v] of Object.entries(props)) {
    if (k.startsWith('on')) el.addEventListener(k.slice(2), v);
    else if (v === true) el.setAttribute(k, '');
    else if (v !== false && v != null) el.setAttribute(k, v);
  }
  el.append(...kids.flat().filter((x) => x != null && x !== false));
  return el;
}

async function api(url, body) {
  let res;
  try {
    res = await fetch(url, body && { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body), keepalive: true });
  } catch { throw new Error('Serwer poligonu nie odpowiada. Uruchom go ponownie: npm start.'); }
  const data = await res.json();
  if (!res.ok) throw new Error(data.blad);
  return data;
}

// Tyle Markdowna, ile potrzebują scenariusze: nagłówki, listy, kod, pogrubienie.
function inline(s) {
  return s.split(/(`[^`]+`|\*\*[^*]+\*\*)/).map((p) => {
    if (p.startsWith('`')) return h('code', {}, p.slice(1, -1));
    if (p.startsWith('**')) return h('strong', {}, p.slice(2, -2));
    return p;
  });
}
function markdown(src) {
  return src.trim().split(/(```[\s\S]*?```)/).flatMap((part) => {
    if (part.startsWith('```')) return h('pre', {}, h('code', {}, part.replace(/^```\w*\n|\n?```$/g, '')));
    return part.trim().split(/\n{2,}/).filter(Boolean).map((b) => {
      if (b.startsWith('## ')) return h('h2', {}, inline(b.slice(3)));
      const lines = b.split('\n');
      if (/^- /.test(b)) return h('ul', {}, lines.map((l) => h('li', {}, inline(l.slice(2)))));
      if (/^\d+\. /.test(b)) return h('ol', {}, lines.map((l) => h('li', {}, inline(l.replace(/^\d+\. /, '')))));
      return h('p', {}, inline(lines.join(' ')));
    });
  });
}

const date = (iso) => new Date(iso).toLocaleDateString('pl-PL', { day: 'numeric', month: 'long' });
const hintsText = (n) => (n === 0 ? 'bez podpowiedzi' : `podpowiedzi: ${n}`);

let leave = () => {};
async function route() {
  leave(); leave = () => {};
  const m = location.hash.match(/^#\/(\d+\.\d+)$/);
  try { await (m ? taskView(m[1]) : roomView()); } catch (e) {
    app.replaceChildren(h('div', { class: 'room' },
      h('p', { class: 'problem', role: 'alert' }, e.message),
      h('div', { class: 'row' }, h('button', { class: 'btn main', onclick: route }, 'Spróbuj ponownie'), h('a', { class: 'btn', href: '#/' }, 'Wszystkie szafy'))));
  }
}
addEventListener('hashchange', route);

/* ---------- Serwerownia ---------- */

function unitMeta(z) {
  const p = z.postep;
  if (p.due) return 'Pora na powtórkę';
  if (p.started && !p.result) return 'W toku';
  if (p.lastResult) return `${p.lastResult === 'zaliczone' ? 'Zaliczone' : 'Poddane'}, ${hintsText(p.lastHints)}`;
  return `${z.typ}, ${z.poziom}, ${z.czas} min`;
}

async function roomView() {
  document.title = 'Poligon';
  const { dzialy, problem } = await api('/api/program');
  app.replaceChildren(h('div', { class: 'room' },
    h('header', {},
      h('h1', {}, 'Poligon'),
      h('p', {}, 'Maszyny z żółtą etykietą są gotowe do pracy. Pozostałe miejsca czekają na zbudowanie.'),
      h('a', { class: 'btn', href: '/api/notatki.md' }, 'Pobierz notatki')),
    problem && h('p', { class: 'problem', role: 'alert' }, problem),
    h('div', { class: 'floor' }, dzialy.map((d) => h('section', { class: 'rack' },
      h('h2', {}, `${d.nr}. ${d.nazwa}`),
      h('ul', { class: 'rails' }, d.zadania.map((z) => h('li', {}, z.gotowe
        ? h('a', { class: `unit${z.postep.due ? ' due' : ''}`, href: `#/${z.id}` },
          h('span', { class: 'no' }, z.id), h('span', { class: 'tape' }, z.nazwa),
          h('span', { class: 'meta' }, unitMeta(z)))
        : h('div', { class: 'unit blank' }, h('span', {}, z.id), h('span', {}, z.nazwa))))))))));
}

/* ---------- Zadanie ---------- */

async function taskView(id) {
  let s = await api(`/api/scenariusz/${id}`);
  const { dzialy } = await api('/api/program');
  document.title = `${s.nazwa} – Poligon`;
  let tab = 'zgloszenie';
  let term = null; let ws = null; let fit = null;
  let working = s.zajeta; let gone = false; let retry; let noteTimer; let pendingNotes = null;

  const root = h('div', { class: 'task' });
  const led = h('span', { class: 'led' });
  const state = h('span', { class: 'state', role: 'status' });
  const buttons = h('div', { class: 'row' });
  const tabs = h('div', { class: 'tabs', role: 'tablist' });
  const sheet = h('div', { class: 'sheet', tabindex: '0', role: 'tabpanel' });
  const screen = h('div', { class: 'term' });
  const result = h('div', { role: 'status' });
  const rack = dzialy.find((d) => d.zadania.some((z) => z.id === id));

  root.append(
    h('a', { class: 'slice', href: '#/', 'aria-label': 'Wróć do szaf', title: 'Wróć do szaf' },
      rack.zadania.map((z) => h('i', { class: [z.gotowe && 'built', z.id === id && 'here', z.postep?.due && 'due'].filter(Boolean).join(' ') }))),
    h('header', { class: 'front' }, led, h('span', { class: 'tape' }, s.host), h('h1', {}, s.nazwa), state, buttons),
    h('aside', { class: 'side', 'aria-label': 'Zgłoszenie i notatki' }, tabs, sheet),
    h('section', { class: 'main', 'aria-label': 'Terminal' }, screen, result,
      h('p', { class: 'keys' }, h('kbd', {}, 'Ctrl+Shift+←'), ' zgłoszenie, ', h('kbd', {}, 'Ctrl+Shift+→'), ' terminal, ',
        h('kbd', {}, 'Ctrl+Shift+Enter'), ' sprawdź, ', h('kbd', {}, 'Ctrl+Shift+C / V'), ' kopiuj i wklej')));
  app.replaceChildren(root);

  // Przycisk, który przed działaniem pyta o potwierdzenie w tym samym miejscu.
  function confirmBtn(label, question, yes, fn) {
    const box = h('span', { class: 'row' });
    const idle = () => box.replaceChildren(h('button', { class: 'btn', disabled: Boolean(working), onclick: ask }, label));
    const ask = () => {
      const ok = h('button', { class: 'btn main', onclick: fn }, yes);
      box.replaceChildren(h('span', {}, question), ok, h('button', { class: 'btn', onclick: () => { idle(); box.firstChild.focus(); } }, 'Anuluj'));
      ok.focus();
    };
    idle();
    return box;
  }

  async function act(name, doing) {
    if (working) return;
    working = doing || null;
    if (doing) render();
    try {
      await flushNotes();
      const next = await api(`/api/scenariusz/${id}/${name}`, {});
      s = next;
      if (next.test) showResult(next.test);
    } catch (e) {
      result.replaceChildren(h('div', { class: 'result', role: 'alert' }, h('p', {}, e.message)));
      s = await api(`/api/scenariusz/${id}`).catch(() => s);
    }
    working = null;
    if (!gone) render();
  }

  function showResult(t) {
    const box = h('div', { class: `result${t.passed ? ' pass' : ''}` },
      h('strong', {}, t.passed ? 'Zaliczone.' : 'Jeszcze nie.'),
      h('ul', {}, t.lines.map((l) => h('li', { class: l.ok ? 'ok' : 'nie' }, h('b', {}, l.ok ? 'spełnione' : 'niespełnione'), l.text))),
      h('div', { class: 'row' },
        t.passed && h('button', { class: 'btn main', onclick: () => { tab = 'omowienie'; root.classList.remove('wide'); renderSide(); sheet.focus(); } }, 'Pokaż omówienie'),
        h('button', { class: 'btn', onclick: () => { result.replaceChildren(); fit?.fit(); term?.focus(); } }, 'Zamknij')));
    result.replaceChildren(box);
  }

  const start = () => { result.replaceChildren(); return act('start', 'wstaje'); };
  const check = () => { if (s.maszyna !== 'dziala') return; result.replaceChildren(); act('sprawdz', 'sprawdzanie'); };

  function renderFront() {
    const on = s.maszyna === 'dziala';
    led.className = `led ${working ? 'boot' : on ? 'on' : ''}`;
    state.textContent = { wstaje: 'Maszyna wstaje', gasnie: 'Maszyna się wyłącza', sprawdzanie: s.restart ? 'Sprawdzam. Jeśli wszystko działa, maszyna się zrestartuje.' : 'Sprawdzam' }[working]
      || (on ? 'Działa' : 'Wyłączona');
    buttons.replaceChildren(
      h('button', { class: 'btn', onclick: () => { root.classList.toggle('wide'); fit?.fit(); renderFront(); } }, root.classList.contains('wide') ? 'Pokaż zgłoszenie' : 'Schowaj zgłoszenie'),
      ...(on ? [
        confirmBtn('Resetuj', 'Zmiany na maszynie znikną.', 'Resetuj', () => { result.replaceChildren(); act('reset', 'wstaje'); }),
        confirmBtn('Wyłącz', 'Maszyna zostanie usunięta.', 'Wyłącz', () => { result.replaceChildren(); act('zakoncz', 'gasnie'); }),
        h('button', { class: 'btn main', disabled: Boolean(working), onclick: check }, 'Sprawdź'),
      ] : []));
  }

  function renderSide() {
    const p = s.postep;
    const list = [['zgloszenie', 'Zgłoszenie'], ['podpowiedzi', 'Podpowiedzi'], ['notatki', 'Notatki']];
    if (s.omowienie) list.push(['omowienie', 'Omówienie']);
    if (!list.some(([k]) => k === tab)) tab = 'zgloszenie';
    tabs.replaceChildren(...list.map(([k, label]) => h('button', {
      role: 'tab', 'aria-selected': String(k === tab), onclick: () => { tab = k; renderSide(); [...tabs.children].find((b) => b.getAttribute('aria-selected') === 'true').focus(); },
    }, label)));

    if (tab === 'zgloszenie') {
      sheet.replaceChildren(...markdown(s.zgloszenie),
        h('p', { class: 'dim' }, `${s.typ}, poziom ${s.poziom}, około ${s.czas} min. Na maszynie masz sudo bez hasła.`));
    } else if (tab === 'podpowiedzi') {
      const open = p.started && !p.result;
      const next = p.hints + 1;
      sheet.replaceChildren(
        ...s.podpowiedzi.flatMap((t, i) => [h('h2', {}, `Podpowiedź ${i + 1}`), h('p', {}, inline(t))]),
        !p.started ? h('p', {}, 'Podpowiedzi odsłonisz po uruchomieniu maszyny.') : '',
        open && p.hints < s.ilePodpowiedzi ? confirmBtn(`Odsłoń podpowiedź ${next} z ${s.ilePodpowiedzi}`, 'Zadanie wróci wtedy do powtórki.', 'Odsłoń', () => act('podpowiedz')) : '',
        open ? confirmBtn('Poddaję się', 'Zobaczysz pełne rozwiązanie.', 'Pokaż rozwiązanie', () => { tab = 'omowienie'; act('poddaje'); }) : '');
    } else if (tab === 'notatki') {
      const field = (k, label) => h('label', {}, label, Object.assign(h('textarea', {
        oninput: (e) => { p.notes[k] = e.target.value; pendingNotes = { ...pendingNotes, [k]: e.target.value }; clearTimeout(noteTimer); noteTimer = setTimeout(flushNotes, 600); },
      }), { value: p.notes[k] || '' }));
      sheet.replaceChildren(field('podejrzenia', 'Co podejrzewam'), field('sprawdzone', 'Co sprawdziłem'), field('wynik', 'Co się okazało'),
        h('p', { class: 'dim' }, 'Notatki zapisują się same.'));
    } else {
      const res = p.result === 'zaliczone' ? `Zaliczone, ${hintsText(p.hints)}.` : 'Poddane.';
      sheet.replaceChildren(h('p', {}, res, p.reviewAt ? ` Powtórka od ${date(p.reviewAt)}.` : ''), ...markdown(s.omowienie));
    }
  }

  async function flushNotes() {
    clearTimeout(noteTimer);
    if (!pendingNotes) return;
    const body = pendingNotes; pendingNotes = null;
    try { await api(`/api/scenariusz/${id}/notatki`, body); } catch {
      pendingNotes = { ...body, ...pendingNotes };
      result.replaceChildren(h('div', { class: 'result', role: 'alert' }, h('p', {}, 'Nie udało się zapisać notatek. Zostaw kartę otwartą i sprawdź, czy serwer działa.')));
    }
  }

  function dropTerminal() {
    clearTimeout(retry);
    if (ws) { ws.onclose = null; ws.close(); }
    term?.dispose();
    ws = term = fit = null;
  }

  function renderScreen() {
    if (s.maszyna === 'dziala' && working !== 'wstaje' && working !== 'gasnie') { if (!term) openTerminal(); return; }
    dropTerminal();
    screen.replaceChildren(h('div', { class: 'off' }, working
      ? h('p', {}, working === 'gasnie' ? 'Maszyna się wyłącza.' : 'Maszyna wstaje. Pierwsze uruchomienie może potrwać kilka minut, kolejne kilka sekund.')
      : [h('p', {}, 'Przeczytaj zgłoszenie i uruchom maszynę. Dostaniesz na niej zwykłą powłokę.'),
        h('button', { class: 'btn main', onclick: start }, 'Uruchom maszynę')]));
  }

  async function openTerminal() {
    screen.replaceChildren();
    term = new Terminal({
      fontFamily: '"Iosevka Charon Mono", Consolas, monospace', fontSize: 17, lineHeight: 1.15, scrollback: 5000,
      theme: { background: '#1f2223', foreground: '#dfe1de', cursor: '#efc52f', selectionBackground: '#5a6263',
        black: '#1f2223', red: '#ff8a70', green: '#8fcf8f', yellow: '#efc52f', blue: '#8fb8de', magenta: '#d3a3cf', cyan: '#86cbc7', white: '#dfe1de',
        brightBlack: '#8b9292', brightRed: '#ffa892', brightGreen: '#aee0ab', brightYellow: '#f7d968', brightBlue: '#b0cfeb', brightMagenta: '#e3bfe0', brightCyan: '#a9deda', brightWhite: '#ffffff' },
    });
    const mine = term;
    fit = new FitAddon.FitAddon();
    term.loadAddon(fit);
    term.attachCustomKeyEventHandler((e) => !(e.ctrlKey && e.shiftKey && ['ArrowLeft', 'ArrowRight', 'Enter', 'KeyC', 'KeyV'].includes(e.code)));
    await Promise.all([400, 700].map((w) => document.fonts.load(`${w} 17px "Iosevka Charon Mono"`, 'ał')));
    if (mine !== term) return;
    term.open(screen);
    fit.fit();
    const enc = new TextEncoder();
    term.onData((d) => ws?.readyState === 1 && ws.send(enc.encode(d)));
    term.onResize(sendSize);
    connect();
    term.focus();
  }

  const sendSize = () => ws?.readyState === 1 && ws.send(JSON.stringify({ cols: term.cols, rows: term.rows }));

  function connect() {
    ws = new WebSocket(`ws://${location.host}/terminal/${id}`);
    ws.binaryType = 'arraybuffer';
    ws.onmessage = (e) => { if (typeof e.data === 'string') sendSize(); else term.write(new Uint8Array(e.data)); };
    // Restart maszyny albo "exit" zamyka powłokę, więc łączymy się ponownie.
    ws.onclose = () => {
      if (gone || !term) return;
      term.write('\r\n\x1b[33mPołączenie przerwane, łączę ponownie.\x1b[0m\r\n');
      const again = async () => {
        if (working) { retry = setTimeout(again, 500); return; }
        try { s = { ...s, maszyna: (await api(`/api/scenariusz/${id}`)).maszyna }; } catch { retry = setTimeout(again, 3000); return; }
        if (gone) return;
        if (s.maszyna === 'dziala') connect(); else render();
      };
      retry = setTimeout(again, 1000);
    };
  }

  function render() { renderFront(); renderSide(); renderScreen(); }

  const onKey = (e) => {
    if (!e.ctrlKey || !e.shiftKey) return;
    if (e.target.matches?.('.sheet textarea') && e.code !== 'Enter' && e.code !== 'ArrowRight') return;
    if (e.code === 'ArrowLeft') { root.classList.remove('wide'); renderFront(); fit?.fit(); sheet.focus(); }
    else if (e.code === 'ArrowRight') term?.focus();
    else if (e.code === 'Enter') check();
    else if (e.code === 'KeyC' && term?.hasSelection()) navigator.clipboard.writeText(term.getSelection());
    else return;
    e.preventDefault();
  };
  const watcher = new ResizeObserver(() => { if (term?.element) fit.fit(); });
  watcher.observe(screen);
  addEventListener('keydown', onKey, true);
  addEventListener('pagehide', flushNotes);
  leave = () => {
    gone = true; flushNotes(); dropTerminal(); watcher.disconnect();
    removeEventListener('keydown', onKey, true); removeEventListener('pagehide', flushNotes);
  };

  render();
  // Strona odświeżona w trakcie pracy: czekamy, aż maszyna skończy.
  while (working && s.zajeta && !gone) {
    await new Promise((r) => setTimeout(r, 1000));
    s = await api(`/api/scenariusz/${id}`);
    working = s.zajeta;
    if (!working && !gone) render();
  }
}

route();
