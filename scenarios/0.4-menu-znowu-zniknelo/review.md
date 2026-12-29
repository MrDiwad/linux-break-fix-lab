## Przyczyna

Usługa była sprawna, tylko nikt jej nie włączył do startu z systemem. `systemctl status kantyna` pokazywał `disabled`.

## Rozwiązanie

```
sudo systemctl enable --now kantyna
```

## Dwie różne rzeczy

- `start` i `stop` działają teraz, do restartu.
- `enable` i `disable` decydują o tym, co stanie się przy starcie systemu.
- `enable --now` robi obie naraz.

`enable` tworzy link w `/etc/systemd/system/multi-user.target.wants/`. Skąd wie, gdzie? Z linijki `WantedBy=` w sekcji `[Install]`.

## Gdzie to spotkasz

Po każdej ręcznej instalacji usługi. Szybkie sprawdzenie: `systemctl is-enabled nazwa`. W Dockerze to samo załatwia zasada `restart: unless-stopped`.
