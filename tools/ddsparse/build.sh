#!/usr/bin/env bash
# 독도섬 파서(internal/vocab/parse.go)를 복사해 시험 도구를 만든다. 독도섬 소스는 읽기만 한다.
# 사용: tools/ddsparse/build.sh [docdosum 소스 경로 (기본 ../docdosum)]
set -euo pipefail
cd "$(dirname "$0")/../.."
SRC=${1:-../docdosum}; D=temp/ddsparse
for g in "/c/Program Files/Go/bin" /usr/local/go/bin; do [ -d "$g" ] && PATH="$g:$PATH"; done
command -v go >/dev/null || { echo "go 없음 — 독도섬 파서 시험 생략"; exit 2; }
[ -f "$SRC/internal/vocab/parse.go" ] || { echo "$SRC 없음 — 독도섬 파서 시험 생략"; exit 2; }
rm -rf $D; mkdir -p $D/vocab
cp "$SRC/internal/vocab/parse.go" $D/vocab/
{ echo "package vocab"; echo; sed -n '/^type Term struct/,/^type Triples /p' "$SRC/internal/vocab/load.go";
  grep -m1 -E '^\s*rdfType\s*=' "$SRC/internal/vocab/load.go" | sed 's/^\s*/const /'; } > $D/vocab/types.go
cp tools/ddsparse/main.go $D/; printf 'module ddsparse\n\ngo 1.22\n' > $D/go.mod
(cd $D && go build -o ddsparse.exe .)
