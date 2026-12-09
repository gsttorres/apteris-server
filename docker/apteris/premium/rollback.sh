#!/bin/bash
# Desfaz o deploy.sh: so o banco. Os arquivos voltam pelo git (ver README.md).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
docker exec -i otbr-db-1 sh -c 'exec mariadb -u"$MARIADB_USER" -p"$MARIADB_PASSWORD" "$MARIADB_DATABASE"' < "$here/premium_off.sql"
echo "Banco como antes. Falta voltar os arquivos e reiniciar (README.md)."
