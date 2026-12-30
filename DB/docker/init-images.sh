#!/bin/sh
set -eu
cd /fixtures
# ファイル単位でコピーし、既存の投稿画像・初期素材を上書きしない。
find system contents -type f | while IFS= read -r relative; do
    mkdir -p "/images/$(dirname "$relative")"
    if [ ! -e "/images/$relative" ]; then
        cp "$relative" "/images/$relative"
    fi
done
echo 'Development image assets are ready.'
