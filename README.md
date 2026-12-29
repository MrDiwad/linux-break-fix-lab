# Poligon

A local break-fix lab for learning Linux and DevOps. You get a ticket, a real Linux machine with systemd and a terminal in the browser. You find out what is wrong, fix it, and a test checks the result.

The interface is in Polish. There is no AI in the app.

> **Spoilers:** everything in `scenarios/` gives away the answers. Don't browse it if you plan to solve them.

## Run it

You need Node.js 20+ and Docker 28+ (Docker Desktop on Windows works).

```
npm start
```

Then open http://127.0.0.1:4242. The first start installs the libraries and builds the machine image, which takes a few minutes. Set `PORT` to use a different port.

## How it works

- `server.js` is a small Node server: static files, a JSON API and a WebSocket for the terminal.
- `lib/machines.js` talks to Docker. Each scenario gets its own container and network. Network scenarios also get one or two client containers, to look at the server from outside.
- `lib/scenarios.js` loads scenarios and runs their checks.
- `lib/progress.js` keeps progress and notes in `data/postep.json`.
- `public/` is the interface, in plain JavaScript with xterm.js.
- `program.json` lists the planned scenarios.

Scenarios solved with hints, or given up on, come back for review after 4 days.

Machines keep running when you stop the server, so you can return to them. Switch one off with "Wyłącz" in the app. To remove all of them:

```
docker ps -aq --filter label=poligon.scenariusz
```

lists the containers to pass to `docker rm -f`.

## Security

- The server listens on `127.0.0.1` only. It checks `Host` on every request, and `Origin` on every change and terminal connection.
- Machines run without `--privileged`, mounts or published ports. The only added capability is `SYS_PTRACE`, so that `lsof` and `ss -p` can see processes of other users. It only reaches processes inside the same machine. Network scenarios also get `NET_ADMIN`, so that `ufw` and `iptables` work. It only changes the network of that machine. They can't see your files or the Docker socket.
- Each machine has limits: 1 CPU, 512 MB of memory, 256 processes. Its network is internal, with no internet access.
- systemd needs a writable cgroup tree, so machines use `writable-cgroups=true` with a private cgroup namespace.
- Only containers and networks labelled `poligon.scenariusz` are ever removed.

Don't expose this app to a network. Anyone who can reach it gets a shell.

## Add a scenario

Add one directory to `scenarios/` and restart the server. No code changes are needed.

| File | Purpose |
|---|---|
| `scenario.json` | `id` ("2.1"), `nazwa`, `typ`, `temat`, `poziom`, `czas` (minutes), `host` (hostname), `restart` (check again after a reboot), optional `tmpfs` (small in-memory disks, as in Docker), optional `klienci` (hostnames of client machines), optional `aliasy` (extra DNS names of the machine), optional `wznow` (run `start.sh` again when a stopped machine is resumed) |
| `ticket.md` | The ticket: symptoms and the expected end state, never the cause |
| `setup.sh` | Runs as root while the image is built. Prepares the broken state |
| `start.sh` | Optional. Runs once as root on a fresh machine, for things that can't live in the image, such as last night's logs |
| `check.sh` | Runs as root on the machine. Prints one line per condition: `ok` or `nie`, a tab, then the condition. Always exits with 0 |
| `check-<client>.sh` | Optional. Same as `check.sh`, but runs on that client machine, after `check.sh` |
| `hints.json` | Three hints: where to look, which tool or concept, a narrower cause |
| `review.md` | Shown after solving or giving up |
| `test/` | Scripts for the automatic test, see below |

The first number of `id` picks the rack. An `id` that already exists in `program.json` replaces the planned entry.

Rules for `setup.sh`: give the files you create old dates, including the directories and `/etc/passwd` if you add users, and leave no comments that point to the cause. The script itself is only mounted during the build, so it never ends up on the machine.

Text files support a small part of Markdown: `##` headings, lists, `code`, code blocks and bold.

A scenario with `klienci` is built from `base-siec/` instead of `base/`, with SSH, ufw and iptables. The server and clients get fixed addresses: `10.80.<rack × 20 + number>.10` for the server, then `.11`, `.12` for the clients. From the server you can reach them with `ssh <client>`.

## Test the scenarios

```
npm test
```

or `node test/scenarios.js 2.1` for one of them. For every scenario it uses real machines to confirm that:

- a fresh machine shows the symptom (`test/objaw.sh` exits with 0), fails the check and has no traces of the setup,
- every correct solution passes (`test/dobre-*.sh`, at least two),
- every apparent fix fails (`test/pozorne-*.sh`),
- a reset brings back the initial state.
