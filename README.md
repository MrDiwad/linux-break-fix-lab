# Linux Break-Fix Lab

I practise Linux administration by fixing broken servers. Each task is a ticket from a "user" and a real Debian machine with something wrong on it. I find the cause in the terminal, fix it, and an automatic test checks the result, in many tasks also after a reboot.

![A ticket on the left, the repaired website tested in the terminal, and a passed check below](docs/solved-task.webp)

*Example: the website is down after a reboot. The cause was a syntax error in the nginx config. After my fix both pages load, and the test passes before and after another reboot.*

**What I have practised so far (10 of 28 tasks solved):** systemd services, nginx, file permissions, user accounts, ports, log analysis in the shell.

**Next:** backups and restore, disk space, HTTPS certificates, DNS, firewall (ufw and iptables).

**Who did what:** Claude (AI) built the app and the tasks to my specification. I solve the tasks by myself, sometimes I use built-in hints.

## All tasks

28 tasks are ready, from basics to networking. Git, Docker, CI/CD and Ansible are planned. The interface is in Polish.

![Six racks of tasks: basics, Linux in practice, troubleshooting, network and firewall, Git and Docker, CI/CD with monitoring and Ansible](docs/tasks.webp)

## Run it

You need Node.js 20+ and Docker 28+.

```
npm start
```

Then open http://127.0.0.1:4242. The first start takes a few minutes. Run it only on your own computer: anyone who can reach the app gets a shell.

The answers are in `scenarios/`, so don't look there if you want to solve the tasks yourself.

How it works, security and adding tasks: [technical notes](docs/TECHNICAL.md).
