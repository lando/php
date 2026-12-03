#!/bin/bash
# Usage: mariadb-compat-install.sh
# Creates wrapper scripts to map deprecated mysql commands to mariadb equivalents
# The mariadb-client package is already installed in the base image

set -e

echo "Installing MariaDB compatibility wrappers..."

# MariaDB 11 clients require TLS by default, and lando.cnf is skipped when callers
# such as Drush pass --defaults-file, so pass the flag on the command line too.
# Option-file flags must come first, so the wrapper inserts it after them.
SSL_FLAG="--skip-ssl-verify-server-cert"
for cmd in mariadb mariadb-admin mariadb-dump mariadb-check mariadb-import mariadb-show; do
  real="/usr/bin/$cmd"
  [[ -x "$real" ]] || continue
  if ! timeout 5 "$real" --help 2>/dev/null | grep -q -- '--ssl-verify-server-cert'; then
    echo "  Skipping SSL wrapper for $cmd (client does not support $SSL_FLAG)"
    continue
  fi

  cat > "/usr/local/bin/$cmd" << EOF
#!/bin/bash
args=()
while [[ "\$1" == --no-defaults || "\$1" == --print-defaults || "\$1" == --defaults-*=* ]]; do
  args+=("\$1")
  shift
done
exec -a "\$0" $real "\${args[@]}" $SSL_FLAG "\$@"
EOF
  chmod +x "/usr/local/bin/$cmd"
  echo "  Created SSL wrapper: $cmd"
done

# Create wrapper scripts for each mysql* command that maps to mariadb* equivalent
for cmd in mysql mysqldump mysqladmin mysqlcheck mysqlimport mysqlshow; do
  suffix="${cmd#mysql}"
  mariadb_cmd="mariadb${suffix:+-}${suffix}"

  if command -v "$mariadb_cmd" &> /dev/null; then
    cat > "/usr/local/bin/$cmd" << EOF
#!/bin/bash
exec -a "\$0" $mariadb_cmd "\$@"
EOF
    chmod +x "/usr/local/bin/$cmd"
    echo "  Created wrapper: $cmd -> $mariadb_cmd"
  fi
done

# Create config directory if it doesn't exist
mkdir -p /etc/mysql/conf.d

# Create MySQL client config with compatibility settings
cat > /etc/mysql/conf.d/lando.cnf << 'MYCNF'
[client]
default-character-set=utf8mb4

[client-mariadb]
# Prevent SSL errors when connecting to servers without SSL
disable-ssl-verify-server-cert

MYCNF

echo "MariaDB compatibility wrappers installed"
