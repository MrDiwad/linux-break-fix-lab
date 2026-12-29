for _ in $(seq 10); do pgrep -f '[z]bieracz.py' >/dev/null && break; sleep 0.5; done; sleep 0.5; ss -tlnp | grep -q 9187 && lsof -p $(pgrep -f '[z]bieracz.py' | head -1) | grep -q probki.db
