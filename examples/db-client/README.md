# Database Client Example

This example exists primarily to test database client configuration.

## Start up tests

Run the following commands to get up and running with this example.

```bash
# Should start up successfully
lando poweroff
lando start
```

## Verification commands

Run the following commands to validate things are rolling as they should.

```bash
# MySQL 8.4 client auto-detected for MySQL 8.4 database
lando exec php-mysql84 -- mysql --version | grep -q "mysql"
lando exec php-mysql84 -- mysql --version | grep -q "8.4"
lando exec php-mysql84 -- mysql --version | grep -qv "MariaDB"
```

```bash
# MySQL 8.0 client installed for MySQL 8.0 database
lando exec php-mysql80 -- mysql --version | grep -q "mysql"
lando exec php-mysql80 -- mysql --version | grep -q "8.0"
lando exec php-mysql80 -- mysql --version | grep -qv "MariaDB"
```

```bash
# MariaDB client with wrappers for MariaDB database
lando exec php-mariadb -- mariadb --version | grep -qi "mariadb"
lando exec php-mariadb -- which mysql | grep -q "/usr/local/bin/mysql"
lando exec php-mariadb -- mysql --version | grep -qi "mariadb"
```

```bash
# Auto-detection picks MariaDB when both MySQL and MariaDB services exist
lando exec php-auto -- which mysql | grep -q "/usr/local/bin/mysql"
lando exec php-auto -- mysql --version | grep -qi "mariadb"
```

```bash
# Auto-detection is skipped for PHP versions below 8.3
lando exec php-old -- which mysql | grep -q "/usr/bin/mysql"
```

```bash
# Explicit override works
lando exec php-override -- which mysql | grep -q "/usr/local/bin/mysql"
lando exec php-override -- mysql --version | grep -qi "mariadb"
```

```bash
# Disabled db_client keeps image defaults
lando exec php-disabled -- which mysql | grep -q "/usr/bin/mysql"
```

```bash
# MySQL 8.4 client can connect to MySQL 8.4 database
lando exec php-mysql84 -- mysql -h mysql84 -u testuser -ptestpass testdb -e "SELECT 1"
```

```bash
# MySQL 8.0 client can connect to MySQL 8.0 database
lando exec php-mysql80 -- mysql -h mysql80 -u testuser -ptestpass testdb -e "SELECT 1"
```

```bash
# MariaDB client can connect without SSL errors (disable-ssl-verify-server-cert)
lando exec php-mariadb -- mysql -h mariadb -u testuser -ptestpass testdb -e "SELECT 1"
```

```bash
# MariaDB SSL wrappers are on PATH
lando exec php-mariadb -- which mariadb | grep -q "/usr/local/bin/mariadb"
lando exec php-mariadb -- which mariadb-dump | grep -q "/usr/local/bin/mariadb-dump"
```

```bash
# Unwrapped MariaDB 11 client with --defaults-file fails against a non-TLS server
lando exec php-mariadb -- bash -c 'printf "%s\n" "[client]" "user=testuser" "password=testpass" "host=mariadb106" > /tmp/mariadb106.cnf'
lando exec php-mariadb -- bash -c '/usr/bin/mariadb --defaults-file=/tmp/mariadb106.cnf testdb -e "SELECT 1" 2>&1 | grep -q "ERROR 2026"'
```

```bash
# Wrapped clients with --defaults-file connect to a non-TLS server (Drush sql:*)
lando exec php-mariadb -- mariadb --defaults-file=/tmp/mariadb106.cnf testdb -e "SELECT 1"
lando exec php-mariadb -- mysql --defaults-file=/tmp/mariadb106.cnf testdb -e "SELECT 1"
lando exec php-mariadb -- mariadb-dump --defaults-file=/tmp/mariadb106.cnf testdb > /dev/null
lando exec php-mariadb -- mysqldump --defaults-file=/tmp/mariadb106.cnf testdb > /dev/null
lando exec php-mariadb -- mariadb-admin --defaults-file=/tmp/mariadb106.cnf ping
```

```bash
# mysqldump works without column-statistics errors (skip-column-statistics)
lando exec php-mysql84 -- mysqldump -h mysql84 -u testuser -ptestpass testdb --no-data > /dev/null
```

```bash
# mysqldump works with MariaDB
lando exec php-mariadb -- mysqldump -h mariadb -u testuser -ptestpass testdb --no-data
```

## Destroy tests

Run the following commands to trash this app like nothing ever happened.

```bash
# Should be destroyed with success
lando destroy -y
lando poweroff
```
