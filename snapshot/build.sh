#!/bin/sh
# SPDX-FileCopyrightText: 2026 Conduction B.V.
# SPDX-License-Identifier: EUPL-1.2
#
# Installs the demo once and writes the result to snapshot/out: the database
# as SQL and the Nextcloud config, data directory and .htaccess. None of it
# depends on the CPU architecture, so one snapshot feeds amd64 and arm64.
set -eu

cd "$(dirname "$0")/.."
out=snapshot/out
pg=
nc=
cleanup() { docker rm -f $pg $nc >/dev/null 2>&1 || true; }
trap cleanup EXIT

# BUILD_FLAGS: the token secret and launchpad pin of the Image workflow, in CI.
# shellcheck disable=SC2086
docker build --target apps ${BUILD_FLAGS:-} -t frankendesk-apps .

pg=$(docker run -d -e POSTGRES_DB=nextcloud -e POSTGRES_USER=nextcloud \
    -e POSTGRES_PASSWORD=frankendesk postgres:16-alpine)
until docker exec "$pg" pg_isready -q -h localhost -U nextcloud -d nextcloud; do sleep 1; done

nc=$(docker create --network "container:$pg" --entrypoint /seed.sh frankendesk-apps)
docker cp snapshot/seed.sh "$nc":/seed.sh
docker start -a "$nc"

docker exec -i "$pg" psql -q -v ON_ERROR_STOP=1 -U nextcloud -d nextcloud < snapshot/demo.sql
docker exec "$pg" psql -q -U nextcloud -d nextcloud -c 'DELETE FROM oc_openregister_tenant_keys'
# Dossiq registers two API consumers for its development and test clients.
# Their credentials are encrypted with the instance secret, so they would be
# unreadable in every container; the demo does not use them.
docker exec "$pg" psql -q -U nextcloud -d nextcloud -c \
    "DELETE FROM oc_openregister_consumers WHERE name IN ('procest-admin', 'procest-limited')"

rm -rf "$out"
mkdir -p "$out"
docker cp "$nc":/usr/src/nextcloud/config/config.php "$out/config.php"
docker cp "$nc":/usr/src/nextcloud/data "$out/data"
rm -f "$out/data/nextcloud.log"
docker cp "$nc":/usr/src/nextcloud/.htaccess "$out/.htaccess"
{
    docker exec "$pg" pg_dumpall -U nextcloud --roles-only | grep -vx 'CREATE ROLE nextcloud;'
    docker exec "$pg" pg_dump -U nextcloud --create nextcloud
} > "$out/db.sql"

if grep -q -E 'Encryption\$|\|[0-9a-f]{32}\|[0-9a-f]{128}\|[0-9]' "$out/db.sql"; then
    echo "The snapshot holds values encrypted with the instance secret." >&2
    exit 1
fi
echo "Snapshot written to $out."
