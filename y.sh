#!/data/data/com.termux/files/usr/bin/bash

# Aller dans l'environnement proot Ubuntu et exécuter les commandes suivantes :
proot -0 -w /root -r ~/ubuntu \
  -b /dev/ -b /proc/ -b /sys/ -b /data/data/com.termux/files/home \
  -b /data/data/com.termux/files/usr/tmp:/tmp \
  -b /storage/emulated/0:/sdcard \
  /usr/bin/env -i \
  HOME=/root TERM="$TERM" LANG=C.UTF-8 PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
  /bin/bash -c "
su - postgres -c '/usr/lib/postgresql/16/bin/pg_ctl -D /var/lib/postgresql/16/main restart'
su - postgres -c 'psql -U postgres -d gestion_stock'
"
