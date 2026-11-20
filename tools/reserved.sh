#!/usr/bin/env bash
# 예약 이름 목록 만들기: 이 세트 밖의 SKOS 체계(독도섬 제공 체계 초안 등)에 이미 있는 이름.
# 이 세트의 별칭이 예약 이름과 같으면 별칭에서 뺀다 (독도섬: 같은 이름 = 같은 태그).
# 사용: tools/reserved.sh <ttl ...>   -> tools/lists/reserved-labels.txt (스냅숏, 커밋한다)
set -euo pipefail
cd "$(dirname "$0")/.."
source tools/env.sh
args=(); for f in "$@"; do args+=(--data "$f"); done
{ echo "# 예약 이름 (소문자). 원천: $*"; echo "# 만든 날: $(date +%F)";
  $J/sparql "${args[@]}" --query tools/queries/labels.rq --results=tsv | tail -n +2 | sed -E 's/^"(.*)"$/\1/'; } > tools/lists/reserved-labels.txt
echo "reserved: $(grep -vc '^#' tools/lists/reserved-labels.txt)"
