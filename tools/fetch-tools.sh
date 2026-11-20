#!/usr/bin/env bash
# 검증 도구 받기 (폐쇄망: 미리 받은 파일을 temp/tools 에 두면 받지 않는다)
# Apache Jena (Apache-2.0) + skohub-shapes SKOS SHACL (Apache-2.0)
set -euo pipefail
cd "$(dirname "$0")/.."
D=temp/tools; mkdir -p "$D"
JV=6.2.0; SHAPES_REF=main
if [ ! -d "$D/apache-jena-$JV" ]; then
  [ -f "$D/apache-jena-$JV.zip" ] || curl -fsSL -o "$D/apache-jena-$JV.zip" "https://dlcdn.apache.org/jena/binaries/apache-jena-$JV.zip"
  want=$(curl -fsSL "https://dlcdn.apache.org/jena/binaries/apache-jena-$JV.zip.sha512" | awk '{print $1}' || true)
  got=$(sha512sum "$D/apache-jena-$JV.zip" | awk '{print $1}')
  [ -z "$want" ] || [ "$want" = "$got" ] || { echo "sha512 불일치"; exit 1; }
  (cd "$D" && unzip -q "apache-jena-$JV.zip")
fi
for f in skos.shacl.ttl skos.bestPractice.shacl.ttl; do
  [ -f "$D/$f" ] || curl -fsSL -o "$D/$f" "https://raw.githubusercontent.com/skohub-io/skohub-shapes/$SHAPES_REF/$f"
done
echo "ok: $D"
