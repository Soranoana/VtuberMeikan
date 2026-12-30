#!/bin/sh
# PostgreSQL公式イメージから、空のPGDATAの初回構築時だけ呼ばれる。
set -eu
: "${POSTGRES_DB:?}"
: "${POSTGRES_USER:?}"
: "${IMAGE_SYSTEM_BUCKET:?}"
: "${IMAGE_CONTENTS_BUCKET:?}"

for ddl in /db/DDL/V*.sql; do
    echo "Applying $(basename "$ddl")"
    psql -X --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
        --set ON_ERROR_STOP=1 --file "$ddl"
done
psql -X --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
    --set ON_ERROR_STOP=1 --set "system_bucket=$IMAGE_SYSTEM_BUCKET" \
    --file /db/seed/figma_sns_images.sql
psql -X --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
    --set ON_ERROR_STOP=1 --set "contents_bucket=$IMAGE_CONTENTS_BUCKET" \
    --file /db/seed/content_samples.sql
# 初期化途中の失敗をhealthyと誤判定しない。
touch "$PGDATA/.vtuber-init-complete"
