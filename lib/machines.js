// Obsługa maszyn: obrazy, kontenery i sieci oznaczone etykietą tej aplikacji.
const fs = require('node:fs');
const path = require('node:path');
const { spawn } = require('node:child_process');
const Docker = require('dockerode');

const LABEL = 'poligon.scenariusz';
const docker = new Docker();
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

function build(args, input) {
  return new Promise((resolve, reject) => {
    const p = spawn('docker', ['build', '-q', ...args], { windowsHide: true, env: { ...process.env, DOCKER_BUILDKIT: '1' } });
    let err = '';
    p.stderr.on('data', (d) => { err += d; });
    p.stdout.resume();
    p.on('error', reject);
    p.on('close', (code) => (code === 0 ? resolve() : reject(new Error(`Budowa obrazu nie powiodła się. ${err.slice(-600)}`))));
    p.stdin.on('error', () => {});
    p.stdin.end(input || '');
  });
}

let baseReady;
function ensureBase() {
  baseReady ||= build(['-t', 'poligon-base', path.join(__dirname, '..', 'base')]).catch((e) => { baseReady = null; throw e; });
  return baseReady;
}

// Zadania sieciowe mają własną bazę z SSH i firewallem.
let netReady;
function ensureNetBase() {
  netReady ||= ensureBase().then(() => build(['-t', 'poligon-siec', path.join(__dirname, '..', 'base-siec')])).catch((e) => { netReady = null; throw e; });
  return netReady;
}

const names = (sc, suffix = '') => ({
  image: `poligon-s${sc.id}`,
  box: `poligon-m${sc.id}${suffix}`,
  net: `poligon-n${sc.id}${suffix}`,
});
const clients = (sc) => sc.klienci || [];
const boxName = (sc, suffix, host) => names(sc, suffix).box + (host ? `-${host}` : '');

// Zadania z drugim komputerem mają stałe adresy, bo reguły firewalla się do nich odwołują.
// Testy (przyrostek -tN) dostają osobne podsieci, żeby mogły iść równolegle.
function addresses(sc, suffix = '') {
  const [rack, nr] = sc.id.split('.').map(Number);
  const m = suffix.match(/^-t(\d+)$/);
  const prefix = `10.${80 + (m ? Number(m[1]) + 1 : suffix ? 40 : 0)}.${rack * 20 + nr}`;
  const ip = Object.fromEntries([sc.host, ...clients(sc)].map((h, i) => [h, `${prefix}.${10 + i}`]));
  return { subnet: `${prefix}.0/24`, ip };
}

const building = new Map();
function buildImage(sc) {
  // Dwie budowy tego samego obrazu naraz kończą się błędem, więc czekamy na wspólną.
  if (!building.has(sc.id)) building.set(sc.id, doBuild(sc).finally(() => building.delete(sc.id)));
  return building.get(sc.id);
}

async function doBuild(sc) {
  const base = sc.klienci ? 'poligon-siec' : 'poligon-base';
  await (sc.klienci ? ensureNetBase() : ensureBase());
  // Skrypt jest tylko podpięty na czas budowy, więc nie zostaje w maszynie.
  const dockerfile = `FROM ${base}\nRUN --mount=type=bind,target=/mnt bash /mnt/setup.sh\n`;
  await build(['-t', names(sc).image, '-f', '-', sc.dir], dockerfile);
}

const ignore404 = (e) => { if (e.statusCode !== 404) throw e; };

async function removeBox(name) {
  const box = docker.getContainer(name);
  const info = await box.inspect().catch(ignore404);
  if (!info) return;
  if (!info.Config.Labels?.[LABEL]) throw new Error(`Kontener ${name} nie należy do tej aplikacji.`);
  await box.remove({ force: true, v: true }).catch(ignore404);
}

async function remove(sc, suffix) {
  const n = names(sc, suffix);
  await Promise.all([undefined, ...clients(sc)].map((h) => removeBox(boxName(sc, suffix, h))));
  const net = docker.getNetwork(n.net);
  const netInfo = await net.inspect().catch(ignore404);
  if (netInfo?.Labels?.[LABEL]) await net.remove().catch(ignore404);
}

async function create(sc, suffix) {
  const n = names(sc, suffix);
  const Labels = { [LABEL]: sc.id };
  await remove(sc, suffix);
  await buildImage(sc);
  // Sieć wewnętrzna: maszyna nie widzi internetu ani sieci domowej.
  const adr = sc.klienci && addresses(sc, suffix);
  await docker.createNetwork({ Name: n.net, Internal: true, Labels, ...(adr && { IPAM: { Config: [{ Subnet: adr.subnet }] } }) });
  const fixed = (host) => ({ NetworkingConfig: { EndpointsConfig: { [n.net]: {
    ...(adr && { IPAMConfig: { IPv4Address: adr.ip[host] } }),
    ...(sc.aliasy && host === sc.host && { Aliases: sc.aliasy }), // dodatkowe nazwy serwera w DNS
  } } } });
  const ExtraHosts = adr && Object.entries(adr.ip).map(([h, ip]) => `${h}:${ip}`);
  const box = await docker.createContainer({
    name: n.box, Image: n.image, Hostname: sc.host, Labels, ...fixed(sc.host),
    HostConfig: {
      NetworkMode: n.net, ExtraHosts,
      CgroupnsMode: 'private',
      SecurityOpt: ['writable-cgroups=true'],
      // Bez tego lsof i ss -p nie widzą procesów innych użytkowników, nawet z sudo.
      // Dotyczy tylko procesów w tej maszynie, bo ma ona własną przestrzeń PID.
      // NET_ADMIN pozwala zmieniać firewall, ale tylko w sieci tej maszyny.
      CapAdd: sc.klienci ? ['SYS_PTRACE', 'NET_ADMIN'] : ['SYS_PTRACE'],
      Tmpfs: { '/run': '', '/run/lock': '', ...sc.tmpfs },
      Memory: 512 * 1024 * 1024, MemorySwap: 512 * 1024 * 1024,
      NanoCpus: 1e9, PidsLimit: 256,
    },
  });
  // Drugie komputery służą tylko do sprawdzania serwera z zewnątrz: SSH i nic więcej.
  const others = await Promise.all(clients(sc).map((h) => docker.createContainer({
    name: boxName(sc, suffix, h), Image: 'poligon-siec', Hostname: h, Labels, StopSignal: 'SIGTERM', ...fixed(h),
    Cmd: ['sh', '-c', 'mkdir -p /run/sshd; exec /usr/sbin/sshd -D'],
    HostConfig: { NetworkMode: n.net, ExtraHosts, Init: true, Memory: 128 * 1024 * 1024, MemorySwap: 128 * 1024 * 1024, NanoCpus: 5e8, PidsLimit: 64 },
  })));
  await Promise.all([box, ...others].map((b) => b.start()));
  await waitBoot(sc, suffix);
  await prepare(sc, suffix);
}

// Opcjonalny start.sh przygotowuje to, czego nie da się zapisać w obrazie,
// na przykład logi z ostatniej nocy albo zawartość małego dysku w pamięci.
async function prepare(sc, suffix) {
  const file = path.join(sc.dir, 'start.sh');
  if (!fs.existsSync(file)) return;
  const r = await runScript(sc, fs.readFileSync(file, 'utf8').replace(/\r\n/g, '\n'), suffix);
  if (r.code !== 0) throw new Error('Nie udało się przygotować maszyny. Zresetuj ją.');
}

async function status(sc, suffix) {
  const info = await docker.getContainer(names(sc, suffix).box).inspect().catch(ignore404);
  if (!info) return 'brak';
  return info.State.Running ? 'dziala' : 'zatrzymana';
}

// Skrypt idzie przez stdin i kończy się bajtem zerowym, bo potok nazwany Windows
// nie pozwala zamknąć samego wejścia. Na liście procesów treści skryptu nie widać.
const runScript = (sc, script, suffix, host) => run(sc, ['bash', '-c', 'IFS= read -r -d "" s; exec </dev/null; eval "$s"'], { input: script, suffix, host });

// Uruchamia komendę jako root i oddaje jej wyjście. Pole host wskazuje drugi komputer.
async function run(sc, Cmd, { input, env = [], suffix, host } = {}) {
  const exec = await docker.getContainer(boxName(sc, suffix, host)).exec({
    Cmd, Env: ['LANG=C.UTF-8', ...env], AttachStdin: input !== undefined, AttachStdout: true, AttachStderr: true,
  });
  const stream = await exec.start({ hijack: true, stdin: input !== undefined });
  const chunks = { out: [], err: [] };
  const { PassThrough } = require('node:stream');
  const out = new PassThrough(); const err = new PassThrough();
  out.on('data', (d) => chunks.out.push(d)); err.on('data', (d) => chunks.err.push(d));
  docker.modem.demuxStream(stream, out, err);
  if (input !== undefined) stream.write(`${input}\0`);
  await new Promise((resolve, reject) => { stream.on('end', resolve); stream.on('close', resolve); stream.on('error', reject); });
  let code = null;
  for (let i = 0; i < 20 && code === null; i++) { code = (await exec.inspect()).ExitCode; if (code === null) await sleep(50); }
  return { code, out: Buffer.concat(chunks.out).toString(), err: Buffer.concat(chunks.err).toString() };
}

async function waitBoot(sc, suffix) {
  for (let i = 0; i < 80; i++) {
    const r = await run(sc, ['systemctl', 'is-system-running'], { suffix }).catch(() => null);
    if (r && /running|degraded/.test(r.out)) return;
    await sleep(500);
  }
  throw new Error('Maszyna nie wstała w ciągu 40 sekund. Zresetuj ją.');
}

async function resume(sc, suffix) {
  const running = (e) => { if (e.statusCode !== 304) throw e; };
  await Promise.all(clients(sc).map((h) => docker.getContainer(boxName(sc, suffix, h)).start().catch(running)));
  await docker.getContainer(names(sc, suffix).box).start();
  await waitBoot(sc, suffix);
  if (sc.tmpfs || sc.wznow) await prepare(sc, suffix); // dysk w pamięci i ręcznie uruchomione programy znikają po zatrzymaniu
}

async function restart(sc, suffix) {
  await docker.getContainer(names(sc, suffix).box).restart({ t: 10 });
  await waitBoot(sc, suffix);
}

async function openShell(sc) {
  const exec = await docker.getContainer(names(sc).box).exec({
    // Pierwsza linia to nazwa terminala. Bez niej nie da się go potem zamknąć.
    Cmd: ['sh', '-c', 'tty; exec bash -l'], User: 'dawid', WorkingDir: '/home/dawid',
    Env: ['TERM=xterm-256color', 'LANG=C.UTF-8'],
    AttachStdin: true, AttachStdout: true, AttachStderr: true, Tty: true,
  });
  const tty = await exec.start({ hijack: true, stdin: true, Tty: true });
  const name = await new Promise((resolve, reject) => {
    let buf = Buffer.alloc(0);
    const onData = (d) => {
      buf = Buffer.concat([buf, d]);
      const end = buf.indexOf('\n');
      if (end < 0) return;
      tty.pause(); tty.off('data', onData);
      if (buf.length > end + 1) tty.unshift(buf.subarray(end + 1));
      resolve(buf.subarray(0, end).toString().trim());
    };
    tty.on('data', onData); tty.once('error', reject); tty.once('end', () => reject(new Error('Powłoka się zamknęła.')));
  });
  // Tak samo jak zerwane SSH: powłoka i programy w tym terminalu dostają SIGHUP.
  const close = async () => {
    if (/^\/dev\/pts\/\d+$/.test(name)) await run(sc, ['pkill', '-HUP', '-t', name.slice(5)]).catch(() => {});
    tty.destroy();
  };
  return { exec, tty, close };
}

async function dockerProblem() {
  try {
    const v = await docker.version();
    if (Number(v.Version.split('.')[0]) < 28) return `Potrzebny jest Docker 28 lub nowszy, a działa ${v.Version}. Zaktualizuj Docker Desktop.`;
    return null;
  } catch {
    return 'Docker nie odpowiada. Uruchom Docker Desktop i poczekaj, aż pokaże „Engine running”.';
  }
}

module.exports = { create, remove, status, run, runScript, resume, restart, openShell, dockerProblem, ensureBase, ensureNetBase };
