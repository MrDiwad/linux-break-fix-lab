groupadd oferta; usermod -aG oferta ania; usermod -aG oferta bartek
chgrp -R oferta /srv/oferta; chmod -R g+rwX,o+rX /srv/oferta; find /srv/oferta -type d -exec chmod g+s {} +
