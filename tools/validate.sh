#!/usr/bin/env bash
# 검증: 1) 독도섬 파서 부분집합 규칙  2) Turtle 문법(Jena riot)  3) SKOS SHACL(skohub-shapes)  4) 세트 규칙(SPARQL)
# 사용: tools/validate.sh [ttl ...]  (기본: vocab/**/*.ttl)
set -uo pipefail
cd "$(dirname "$0")/.."
J=temp/tools/apache-jena-6.2.0/bin
[ -x $J/riot ] || bash tools/fetch-tools.sh >/dev/null
if [ -z "${JAVA_HOME:-}" ] && ! command -v java >/dev/null; then
  for d in "/c/Program Files/jdk-21" /usr/lib/jvm/java-21-openjdk /usr/lib/jvm/jre-21; do [ -d "$d" ] && export JAVA_HOME="$d" && break; done
fi
[ -n "${JAVA_HOME:-}" ] && export PATH="$JAVA_HOME/bin:$PATH"
files=("$@"); [ ${#files[@]} -eq 0 ] && mapfile -t files < <(find vocab -name '*.ttl' | sort)
fail=0
for f in "${files[@]}"; do ff=0
  # 1) 독도섬 파서: 모음 ( ) · 빈 노드 [ ] · @base 금지, BOM 금지 (문자열 밖만 근사 검사)
  if head -c3 "$f" | grep -q $'\xef\xbb\xbf'; then echo "FAIL bom $f"; fail=1; ff=1; fi
  if sed -E 's/"([^"\]|\.)*"//g; s/<[^>]*>//g; s/#.*$//' "$f" | grep -n -E '[][()]|@base|^\s*BASE' >/dev/null; then echo "FAIL docdosum-subset $f"; fail=1; ff=1; fi
  # 2) 문법
  if ! $J/riot --validate --strict "$f" >temp/riot.log 2>&1; then echo "FAIL syntax $f"; cat temp/riot.log; fail=1; continue; fi
  # 3) SKOS SHACL
  for s in skos.shacl.ttl; do
    $J/shacl validate --shapes temp/tools/$s --data "$f" > temp/shacl.out 2>&1
    if ! grep -q 'sh:conforms *true' temp/shacl.out; then echo "FAIL shacl($s) $f"; grep -E 'sh:resultMessage|sh:focusNode' temp/shacl.out | head -20; fail=1; ff=1; fi
  done
  [ "${ff:-0}" = 1 ] || echo "ok   $f"
done
# 4) 세트 규칙
args=(); for f in "${files[@]}"; do args+=(--data "$f"); done
for q in check-basic check-ko-unique; do
  out=$($J/sparql "${args[@]}" --query tools/queries/$q.rq --results=tsv 2>&1 | tail -n +2)
  if [ -n "$out" ]; then echo "FAIL $q"; echo "$out" | head -30; fail=1; else echo "ok   $q"; fi
done
# 5) 독도섬 파서 (go 와 ../docdosum 소스가 있을 때)
if [ -x temp/ddsparse/ddsparse.exe ] || bash tools/ddsparse/build.sh >/dev/null 2>&1; then
  temp/ddsparse/ddsparse.exe "${files[@]}" || fail=1
else echo "skip docdosum-parse (go 또는 docdosum 소스 없음)"; fi
exit $fail
