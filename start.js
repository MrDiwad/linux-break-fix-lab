// Jedna komenda: doinstaluje biblioteki, jeśli ich brakuje, i uruchomi serwer.
const fs = require('node:fs');
const path = require('node:path');
const { spawnSync } = require('node:child_process');

if (Number(process.versions.node.split('.')[0]) < 20) {
  console.error(`Potrzebny jest Node.js 20 lub nowszy, a masz ${process.versions.node}. Pobierz go z https://nodejs.org`);
  process.exit(1);
}
if (!fs.existsSync(path.join(__dirname, 'node_modules', 'dockerode'))) {
  console.log('Pierwsze uruchomienie: instaluję biblioteki.');
  const r = spawnSync('npm install --no-fund --no-audit', { cwd: __dirname, stdio: 'inherit', shell: true });
  if (r.status !== 0) {
    console.error('Instalacja nie powiodła się. Sprawdź połączenie z internetem i spróbuj ponownie.');
    process.exit(1);
  }
}
require('./server.js');
