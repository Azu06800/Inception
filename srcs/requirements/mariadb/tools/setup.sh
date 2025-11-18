#!/bin/bash
set -e

SQL_PASSWORD=$(cat /run/secrets/db_password)
SQL_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)

mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld

if [ ! -f /var/lib/mysql/.installed ]; then
	echo ">>> Initialisation de MariaDB..."
	mysql_install_db --user=mysql --ldata=/var/lib/mysql > /dev/null

	echo ">>> Lancement temporaire..."
	mariadbd --user=mysql --skip-networking --socket=/run/mysqld/mysqld.sock &
	sleep 5

	echo ">>> Configuration initiale..."
	mysql --socket=/run/mysqld/mysqld.sock << EOF
CREATE DATABASE IF NOT EXISTS \`${SQL_DATABASE}\`;
CREATE USER IF NOT EXISTS '${SQL_USER}'@'%' IDENTIFIED BY '${SQL_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${SQL_DATABASE}\`.* TO '${SQL_USER}'@'%';
ALTER USER 'root'@'localhost' IDENTIFIED BY '${SQL_ROOT_PASSWORD}';
FLUSH PRIVILEGES;
EOF

	echo ">>> Arrêt instance temporaire..."
	mysqladmin --socket=/run/mysqld/mysqld.sock -p"${SQL_ROOT_PASSWORD}" shutdown

	touch /var/lib/mysql/.installed
fi

echo ">>> Démarrage permanent..."
exec mariadbd --user=mysql
