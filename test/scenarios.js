// Test scenariuszy na prawdziwych maszynach. Nie wypisuje przyczyn ani rozwiązań.
// node test/scenarios.js [id ...]
const fs = require('node:fs');
const path = require('node:path');
const machines = require('../lib/machines');
const scenarios = require('../lib/scenarios');

const PARALLEL = 7;
let failed = 0;

async function cases(sc) {
  const files = fs.readdirSync(path.join(sc.dir, 'test')).sort();
  const good = files.filter((f) => f.startsWith('dobre-'));
  const bad = files.filter((f) => f.startsWith('pozorne-'));
  if (good.length < 2) throw new Error(`${sc.id}: potrzebne są co najmniej dwa poprawne rozwiązania.`);
  const apply = (s, file) => machines.runScript(sc, scenarios.read(sc, `test/${file}`), s);
  return [
    ['świeża maszyna: objaw zgodny, test nie przechodzi, brak śladów', async (s) => {
      // Nic nie może być nowsze niż obraz bazowy ani zostać po skrypcie psującym.
      // Wyjątek: daty ustawione celowo w setup.sh mają równe zero sekund i ułamków.
      const traces = await machines.run(sc, ['bash', '-c',
        'find /etc /opt /srv /home /root /usr/local /var/www /mnt /tmp -mindepth 1 -newer /etc/timezone ! -path "/etc/resolv.conf" ! -path "/etc/hosts" ! -path "/etc/hostname" ! -path "/etc/mtab" ! -path "/etc/machine-id" ! -path "/etc/.updated" ! -path "/etc/sudoers.d*" ! -path "/tmp/systemd-private*" ! -path "/etc/ld.so.cache" ! -path "/tmp/.*-unix" -printf "%TS %p\\n" 2>/dev/null | grep -v "^00\\.0* "; ls -A /mnt; ls /home/*/.bash_history /root/.bash_history 2>/dev/null; true'], { suffix: s });
      const symptom = await apply(s, 'objaw.sh');
      const res = await scenarios.check(sc, s);
      return [symptom.code === 0 || 'objaw', !res.passed || 'test przeszedł', !traces.out.trim() || `ślady (${traces.out.trim().split('\n').length})`];
    }],
    ...good.map((f) => [`${f}: przechodzi`, async (s) => {
      await apply(s, f);
      return [(await scenarios.check(sc, s)).passed || 'nie przeszło'];
    }]),
    ...bad.map((f) => [`${f}: nie przechodzi`, async (s) => {
      await apply(s, f);
      return [!(await scenarios.check(sc, s)).passed || 'przeszło'];
    }]),
    ['reset przywraca stan początkowy', async (s) => {
      await apply(s, good[0]);
      const fixed = (await scenarios.check(sc, s)).passed;
      await machines.create(sc, s);
      const symptom = await apply(s, 'objaw.sh');
      return [fixed || 'naprawa', symptom.code === 0 || 'objaw po resecie'];
    }],
  ];
}

(async () => {
  const problem = await machines.dockerProblem();
  if (problem) { console.error(problem); process.exit(1); }
  const jobs = [];
  for (const sc of scenarios.loadAll().values()) {
    if (process.argv.length > 2 && !process.argv.slice(2).includes(sc.id)) continue;
    (await cases(sc)).forEach(([name, fn], i) => jobs.push({ sc, name, fn, suffix: `-t${i}` }));
  }
  if (!jobs.length) { console.error('Nie ma takiego scenariusza.'); process.exit(1); }
  const worker = async () => {
    for (let j = jobs.shift(); j; j = jobs.shift()) {
      let problems;
      try {
        await machines.create(j.sc, j.suffix);
        problems = (await j.fn(j.suffix)).filter((r) => r !== true);
      } catch (e) { problems = [e.message]; }
      await machines.remove(j.sc, j.suffix).catch((e) => problems.push(e.message));
      if (problems.length) failed += 1;
      console.log(`${problems.length ? 'BŁĄD' : 'ok  '} ${j.sc.id} ${j.name}${problems.length ? ` [${problems.join(', ')}]` : ''}`);
    }
  };
  await Promise.all(Array.from({ length: PARALLEL }, worker));
  console.log(failed ? `Nieudane: ${failed}` : 'Wszystko przeszło.');
  process.exit(failed ? 1 : 0);
})();
