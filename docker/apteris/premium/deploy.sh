#!/bin/bash
# Apteris: backup do banco, premium permanente e reinicio do servidor e do site.
# DERRUBA quem estiver jogando. Uso: bash ~/apteris/docker/apteris/premium/deploy.sh
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
backup=~/apteris/backups/canary-premium-$(date +%Y%m%d-%H%M%S).sql.gz

docker exec otbr-db-1 sh -c 'exec mariadb-dump --single-transaction --triggers -u"$MARIADB_USER" -p"$MARIADB_PASSWORD" "$MARIADB_DATABASE"' | gzip > "$backup"
gzip -t "$backup"
zcat "$backup" | tail -1 | grep -q 'Dump completed' || { echo "Backup incompleto, nada foi mudado."; exit 1; }
echo "Backup: $backup"

docker exec -i otbr-db-1 sh -c 'exec mariadb -u"$MARIADB_USER" -p"$MARIADB_PASSWORD" "$MARIADB_DATABASE"' < "$here/premium_on.sql"
echo "Banco atualizado."

cd ~/apteris/docker
docker compose restart server myaac
echo "Pronto. Conferir: docker logs --tail 50 otbr-server-1"
