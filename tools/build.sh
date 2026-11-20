#!/usr/bin/env bash
# 기초 체계 생성: country · language · currency (공식 목록 + Wikidata CC0), mime (IANA CC0), units (BIPM SI 브로슈어 + Wikidata)
# 사용: tools/build.sh [--fetch] [버전]
#  --fetch : Wikidata · IANA 를 다시 받는다 (없으면 temp/ 의 받은 파일 재사용 — 폐쇄망 재현용)
# 별칭 거르기는 넣는 순서와 무관하다: 1차 생성 -> 세트 전체에서 겹치는 별칭(ambiguous-alias.rq) + 예약 이름
# (tools/lists/reserved-labels.txt) 을 모아 -> 2차 생성에서 모든 개념의 별칭에서 뺀다.
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
FETCH=0; [ "${1:-}" = "--fetch" ] && { FETCH=1; shift; }
VER=${1:-0.1.0}; DATE=$(date +%F)
OUT=vocab/foundation; mkdir -p "$OUT" temp/iana
UA="skos-ttl-builder/0.1 (vocabulary build script)"
wq() { sed "s/__P__/$2/g" "$1" > temp/q.rq; curl -fsS -A "$UA" -H "Accept: text/tab-separated-values" --data-urlencode query@temp/q.rq https://query.wikidata.org/sparql; }
CODES="country:cty:P297:iso3166-1-alpha2 language:lang:P218:iso639-1 currency:ccy:P498:iso4217-alpha"
for spec in $CODES; do IFS=: read -r n p prop list <<<"$spec"
  if [ $FETCH = 1 ] || [ ! -s temp/$n.raw.tsv ] || [ ! -s temp/$n.alias.tsv ]; then
    wq tools/queries/by-code.rq.tpl $prop > temp/$n.raw.tsv; wq tools/queries/aliases.rq.tpl $prop > temp/$n.alias.tsv
  fi
done
for t in application audio font haptics image message model multipart text video; do
  if [ $FETCH = 1 ] || [ ! -s temp/iana/$t.csv ]; then curl -fsSL -A "$UA" -o temp/iana/$t.csv https://www.iana.org/assignments/media-types/$t.csv; fi
done
head_of() { sed -e "s/__DATE__/$DATE/" -e "s/__VERSION__/$VER/" tools/headers/$1.ttl > temp/$1.head.ttl; }
codes() { # $1: 추가 제외 목록(소문자 글자, 한 줄에 하나)
  for spec in $CODES; do IFS=: read -r n p prop list <<<"$spec"
    head_of $n
    { [ -f tools/lists/$n.alias.exclude.txt ] && cat tools/lists/$n.alias.exclude.txt
      grep -v '^#' tools/lists/reserved-labels.txt | sed 's/^/*\t/'
      [ -s "$1" ] && sed 's/^/*\t/' "$1"; true; } > temp/$n.exclude.txt
    bash tools/build-codes.sh $n $p tools/lists/$list.txt temp/$n.raw.tsv temp/$n.head.ttl "$OUT/$n.ttl" tools/lists/$n.overrides.tsv temp/$n.alias.tsv temp/$n.exclude.txt
  done; }
head_of mime; bash tools/build-mime.sh temp/iana temp/mime.head.ttl "$OUT/mime.ttl"
head_of units; bash tools/build-units.sh temp/units.head.ttl "$OUT/units.ttl"
: > temp/ambiguous.txt; codes temp/ambiguous.txt 2>/dev/null
args=(); for f in "$OUT"/*.ttl; do args+=(--data "$f"); done
$J/sparql "${args[@]}" --query tools/queries/ambiguous-alias.rq --results=tsv | tail -n +2 | sed -E 's/^"(.*)"$/\1/' > temp/ambiguous.txt
echo "# 세트 안에서 겹친 별칭: $(wc -l < temp/ambiguous.txt) (temp/ambiguous.txt)"
codes temp/ambiguous.txt
