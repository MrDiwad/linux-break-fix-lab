say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

su - dawid -c raport-dnia 2>/dev/null | grep -q 'suma: 1240'; say $? 'raport-dnia działa na Twoim koncie'
runuser -u nobody -- raport-dnia 2>/dev/null | grep -q 'suma: 1240'; say $? 'raport-dnia działa na koncie innego użytkownika'
exit 0
