sleep 1; curl -s -m 2 http://localhost:8040/ | grep -q 'Cennik 2026' && systemctl is-failed -q cennik
