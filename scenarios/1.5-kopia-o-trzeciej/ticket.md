Kopie faktur robiła ręcznie Basia, kiedy pamiętała. Od miesiąca nie pamięta. Zrób z tego coś, co działa samo.

Hania, księgowość

## Co wiemy

- Faktury są w `/srv/faktury`, a kopie w `/srv/kopie`. Leży tam jeszcze 9 starych kopii Basi.
- Serwer bywa w nocy wyłączany.

## Kiedy skończone

- Codziennie o 3:00 powstaje `/srv/kopie/faktury-RRRR-MM-DD.tar.gz` z całym katalogiem `faktury`, na przykład `faktury-2026-12-29.tar.gz`.
- Po każdej kopii zostaje 7 najnowszych, starsze znikają.
- Kopie może czytać tylko root.
- Zajmuje się tym usługa `kopia` z timerem `kopia.timer`. Ręcznie też da się ją uruchomić: `sudo systemctl start kopia`.
- Jeśli serwer był o 3:00 wyłączony, kopia robi się po jego włączeniu.
