#!/usr/bin/env bash
# 기초 공통코드 생성. 사용: tools/build.sh [--fetch] [버전]
#  --fetch : Wikidata 질의를 다시 받는다 (없으면 temp/*.raw.tsv 재사용 — 폐쇄망 재현용)
set -euo pipefail
cd "$(dirname "$0")/.."
FETCH=0; [ "${1:-}" = "--fetch" ] && { FETCH=1; shift; }
VER=${1:-0.1.0}; DATE=$(date +%F)
OUT=vocab/foundation; mkdir -p "$OUT" temp
UA="skos-ttl-builder/0.1 (vocabulary build script)"
for spec in country:cty:P297:iso3166-1-alpha2 language:lang:P218:iso639-1 currency:ccy:P498:iso4217-alpha; do
  IFS=: read -r n p prop list <<<"$spec"
  if [ $FETCH = 1 ] || [ ! -s temp/$n.raw.tsv ]; then
    sed "s/__P__/$prop/g" tools/queries/by-code.rq.tpl > temp/$n.rq
    curl -fsS -A "$UA" -H "Accept: text/tab-separated-values" --data-urlencode query@temp/$n.rq https://query.wikidata.org/sparql > temp/$n.raw.tsv
  fi
  sed -e "s/__DATE__/$DATE/" -e "s/__VERSION__/$VER/" tools/headers/$n.ttl > temp/$n.head.ttl
  bash tools/build-codes.sh $n $p tools/lists/$list.txt temp/$n.raw.tsv temp/$n.head.ttl "$OUT/$n.ttl" tools/lists/$n.overrides.tsv
done
