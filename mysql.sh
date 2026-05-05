#/bin/bash

expect <<EOF

spawn  service apache2  start



expect "root@localhost:~#"
send "service mysql start\r"

expect "root@localhost:~#" 



send "mysql -u root -p"



expect eof

EOF

