say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }
for p in 22 222 7777; do setsid timeout 15 nc -lk "$p" >/dev/null 2>&1 </dev/null & done
sleep 0.4
for _ in $(seq 6); do ss -tlnpH | grep -q ':2222 .*sshd' && break; sleep 1; done
ss -tlnpH | grep -q ':2222 .*sshd'; say $? 'SSH słucha na porcie 2222'
! ss -tlnpH | grep -q ':22 .*sshd'; say $? 'SSH nie słucha już na porcie 22'
exit 0
