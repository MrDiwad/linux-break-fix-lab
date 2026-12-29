say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

e=$(getent passwd ola); h=$(cut -d: -f6 <<<"$e")
[ -n "$e" ] && [ "$(cut -d: -f7 <<<"$e" | xargs -r basename)" = bash ] && [ -d "$h" ] && [ "$(stat -c %U "$h")" = ola ]; say $? 'Jest konto ola z katalogiem domowym i powłoką bash'
su - ola -c 'touch /srv/projekt/.proba && cat /srv/projekt/plan.txt' >/dev/null 2>&1; say $? 'Ola może pracować na plikach projektu'
rm -f /srv/projekt/.proba
[ -n "$e" ] && ! sudo -l -U ola 2>/dev/null | grep -q 'may run' && ! id -nG ola | grep -qwE 'sudo|root'; say $? 'Ola nie ma uprawnień administratora'
blocked=1
if ! su - marek -c true >/dev/null 2>&1; then blocked=0
elif [ "$(passwd -S marek | cut -d' ' -f2)" != P ] && [ ! -s /home/marek/.ssh/authorized_keys ]; then blocked=0; fi
say $blocked 'Marek nie może się zalogować hasłem ani kluczem'
id marek >/dev/null 2>&1 && grep -q '88/2026' /home/marek/notatki.txt && [ "$(stat -c %U /srv/projekt/plan.txt)" = marek ]; say $? 'Konto i pliki Marka zostały'
exit 0
