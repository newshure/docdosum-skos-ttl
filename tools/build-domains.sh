#!/usr/bin/env bash
# 분야별 체계 생성: tools/lists/domains/*.txt -> vocab/domains/*.ttl (받은 원자료 없이 만든다 — 폐쇄망 가능)
# 사용: tools/build-domains.sh [버전]
set -euo pipefail
cd "$(dirname "$0")/.."
VER=${1:-0.1.0}; DATE=${DATE:-$(date +%F)}; L=tools/lists/domains; mkdir -p vocab/domains temp
# 이미 쓰는 이름: 기초 체계의 모든 이름 + 예약 이름 (소문자)
{ grep -hE 'skos:(pref|alt|hidden)Label' vocab/foundation/*.ttl | grep -oE '"([^"\\]|\\.)*"@' | sed -E 's/^"(.*)"@$/\1/'; grep -hv "^#" tools/lists/reserved-labels.txt tools/lists/domains/docdosum-labels.txt; } | gawk '{print tolower($0)}' | sort -u > temp/taken.txt
gawk -v names=temp/taken.txt -v listdir=$L -v headdir=tools/headers -v outdir=vocab/domains -v report=temp/domains.report.txt -v ossdir="oss-taxonomy/" -v date="$DATE" -v ver="$VER" \
  -f tools/build-domain.awk $L/document-type.txt $L/it-technology.txt $L/software-function.txt $L/subject.txt $L/industry.txt
echo "# 뺀 별칭·기존과 같은 이름: temp/domains.report.txt"
