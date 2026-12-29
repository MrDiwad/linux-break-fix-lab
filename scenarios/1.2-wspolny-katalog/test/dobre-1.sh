groupadd oferta; usermod -aG oferta ania; usermod -aG oferta bartek
chgrp -R oferta /srv/oferta; find /srv/oferta -type d -exec chmod 2775 {} +
setfacl -R -m g:oferta:rwX,o::rX /srv/oferta; find /srv/oferta -type d -exec setfacl -d -m g:oferta:rwX,o::rX {} +
