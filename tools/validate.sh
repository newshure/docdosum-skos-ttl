#!/usr/bin/env bash
# 검증: 1) BOM·맨 앞줄 키 주석(# docdosum-key: <개념 체계 이름>)·독도섬 파서 부분집합  2) Turtle 문법(Jena riot)  3) SKOS SHACL(skohub-shapes)
#       4) 세트 규칙(SPARQL): ko/en prefLabel·언어별 1개·inScheme, ko prefLabel 유일, 별칭 겹침 없음(대소문자·언어 무관)
#       5) 예약 이름(tools/lists/reserved-labels.txt): 별칭이 같으면 FAIL, prefLabel 이 같으면 WARN (같은 태그로 묶임)
#       6) 독도섬 실파서 (go 와 ../docdosum 소스가 있을 때)
# 사용: tools/validate.sh [ttl ...]  (기본: vocab/**/*.ttl)
set -uo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
files=("$@"); [ ${#files[@]} -eq 0 ] && mapfile -t files < <(find vocab -name '*.ttl' | sort)
fail=0
for f in "${files[@]}"; do ff=0
  if head -c3 "$f" | grep -q $'\xef\xbb\xbf'; then echo "FAIL bom $f"; fail=1; ff=1; fi
  p=$(sed -nE 's/^([A-Za-z0-9_-]*): a skos:ConceptScheme.*/\1/p' "$f" | head -1); k=$(sed -nE "s#^@prefix $p: <[^>]*/([^/>]+)/?> \\.#\\1#p" "$f" | head -1)
  if [ -z "$k" ] || [ "$(head -n1 "$f")" != "# docdosum-key: $k" ]; then echo "FAIL docdosum-key $f (맨 앞줄: # docdosum-key: ${k:-?} — 개념 체계 IRI 의 이름)"; fail=1; ff=1; fi
  if sed -E 's/"([^"\]|\.)*"//g; s/<[^>]*>//g; s/#.*$//' "$f" | grep -n -E '[][()]|@base|^\s*BASE' >/dev/null; then echo "FAIL docdosum-subset $f"; fail=1; ff=1; fi
  if ! $J/riot --validate --strict "$f" >temp/riot.log 2>&1; then echo "FAIL syntax $f"; cat temp/riot.log; fail=1; continue; fi
  $J/shacl validate --shapes temp/tools/skos.shacl.ttl --data "$f" > temp/shacl.out 2>&1
  if ! grep -q 'sh:conforms *true' temp/shacl.out; then echo "FAIL shacl $f"; grep -E 'sh:resultMessage|sh:focusNode' temp/shacl.out | head -20; fail=1; ff=1; fi
  [ $ff = 1 ] || echo "ok   $f"
done
args=(); for f in "${files[@]}"; do args+=(--data "$f"); done
q() { $J/sparql "${args[@]}" --query tools/queries/$1.rq --results=tsv 2>&1 | tail -n +2; }
for c in check-basic check-ko-unique ambiguous-alias; do
  out=$(q $c); if [ -n "$out" ]; then echo "FAIL $c"; echo "$out" | head -30; fail=1; else echo "ok   $c"; fi
done
if [ -f tools/lists/reserved-labels.txt ]; then
  grep -v '^#' tools/lists/reserved-labels.txt | sort -u > temp/reserved.sorted
  hit=$(q alt-labels | sed -E 's/^"(.*)"$/\1/' | sort -u | comm -12 - temp/reserved.sorted)
  if [ -n "$hit" ]; then echo "FAIL reserved-alias"; echo "$hit" | head -30; fail=1; else echo "ok   reserved-alias"; fi
  hit=$(q pref-labels | sed -E 's/^"(.*)"$/\1/' | sort -u | comm -12 - temp/reserved.sorted)
  [ -n "$hit" ] && { echo "WARN reserved-pref (독도섬 기존 이름과 같아 같은 태그로 묶임):"; echo "$hit" | head -30; } || echo "ok   reserved-pref"
fi
if [ -x temp/ddsparse/ddsparse.exe ] || bash tools/ddsparse/build.sh >/dev/null 2>&1; then
  temp/ddsparse/ddsparse.exe "${files[@]}" || fail=1
else echo "skip docdosum-parse (go 또는 docdosum 소스 없음)"; fi
exit $fail
