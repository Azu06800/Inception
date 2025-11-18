#!/bin/bash
set -e

DB_PASSWORD="$(cat /run/secrets/db_password)"
ROOT_PASSWORD="$(cat /run/secrets/db_root_password)"
ADMIN_PASSWORD="$(cat /run/secrets/credentials)"

WP_PATH="/var/www/html"

echo ">>> Attente de MariaDB..."
until mariadb -h mariadb -u"$SQL_USER" -p"$DB_PASSWORD" -e "SELECT 1;" &> /dev/null
do
	echo "MariaDB pas encore prête..."
	sleep 2
done
echo ">>> MariaDB OK ✔"

if [ ! -f "$WP_PATH/wp-config.php" ]; then
	echo ">>> Téléchargement WordPress..."
	wp core download --allow-root --path="$WP_PATH"

	echo ">>> Création wp-config.php..."
	wp config create \
		--allow-root \
		--path="$WP_PATH" \
		--dbname="$SQL_DATABASE" \
		--dbuser="$SQL_USER" \
		--dbpass="$DB_PASSWORD" \
		--dbhost="mariadb"
fi

if ! wp core is-installed --path="$WP_PATH" --allow-root > /dev/null 2>&1; then
	echo ">>> Installation WordPress..."
	wp core install \
		--allow-root \
		--path="$WP_PATH" \
		--url="$WP_URL" \
		--title="$WP_TITLE" \
		--admin_user="$WP_ADMIN_USER" \
		--admin_password="$ADMIN_PASSWORD" \
		--admin_email="$WP_ADMIN_EMAIL" \
		--skip-email
	
	echo ">>> Création utilisateur non-admin..."
	wp user create "$WP_USER" "$WP_USER_EMAIL" \
	--allow-root \
	--path="$WP_PATH" \
	--role=subscriber \
	--user_pass="$USER_PASSWORD"

	echo ">>> WordPress installé ✔"
else
	echo ">>> WordPress installé ✔"
fi

echo ">>> Démarrage PHP-FPM"
exec php-fpm7.4 -F
