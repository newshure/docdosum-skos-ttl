#!/usr/bin/env bash
# IANA Media Types (CC0, IANA·IETF 2021-11-10 공동 성명) -> SKOS
# 사용: build-mime.sh <iana csv 디렉터리> <머리.ttl> <출력.ttl>
#  최상위 유형 = topConcept (tools/lists/mime.toplevel.tsv), 미디어 타입 = narrower.
#  OBSOLETE/DEPRECATED 항목은 개념으로 만들지 않고, "in favor of X" 가 있으면 X 의 hiddenLabel 로 둔다 (옛 이름으로도 찾기).
#  IRI 로컬 이름: '/' -> ':' , '+' -> '--' (등록부에 ':' 와 '--' 가 없음을 확인, 독도섬 파서·Turtle PN_LOCAL 호환).
#  prefLabel @ko·@en = 미디어 타입 문자열 (등록 이름 자체가 이름). 흔한 이름은 tools/lists/mime.altlabels.tsv.
set -euo pipefail
dir=$1 head=$2 out=$3
cd "$(dirname "$0")/.."
gawk -v HEAD="$head" -v FPAT='([^,]*)|("[^"]*")' '
  function loc(t) { gsub(/\//,":",t); gsub(/\+/,"--",t); return "mime:" t }
  function q(s, l) { return "\"" s "\"@" l }
  FILENAME ~ /toplevel/ { if ($0 ~ /^#/) next; split($0,F,"\t"); top[F[1]]=1; tko[F[1]]=F[2]; ten[F[1]]=F[3]; tdk[F[1]]=F[4]; tde[F[1]]=F[5]; next }
  FILENAME ~ /altlabels/ { if ($0 ~ /^#/ || $0=="") next; split($0,F,"\t"); ako[F[1]]=F[2]; aen[F[1]]=F[3]; next }
  FNR==1 { next }
  {
    name=$1; mt=$2; gsub(/^"|"$/,"",name)
    if (mt=="") next
    if (name ~ /OBSOLETE|DEPRECATED/) {
      if (match(name, /in favou?r of ([A-Za-z0-9.+_-]+\/[A-Za-z0-9.+_-]+)/, mm)) hid[mm[1]]=hid[mm[1]] "\n" mt
      else dropped++
      next
    }
    split(mt, P, "/"); if (!(P[1] in top)) { print "# 모르는 최상위 유형: " mt > "/dev/stderr"; next }
    if (tolower(mt) in seen) { print "# 대소문자만 다른 중복: " mt > "/dev/stderr"; next }
    seen[tolower(mt)]=1; mts[++n]=mt; kids[P[1]]=kids[P[1]] " " loc(mt)
  }
  END {
    while ((getline l < HEAD) > 0) print l
    tn=asorti(top, T)
    printf "\nmime: skos:hasTopConcept"; for (i=1;i<=tn;i++) printf "%s mime:%s", (i>1?" ,":""), T[i]; print " .\n"
    for (i=1;i<=tn;i++) { t=T[i]
      printf "mime:%s a skos:Concept ;\n  skos:inScheme mime: ;\n  skos:topConceptOf mime: ;\n  skos:prefLabel %s , %s ;\n  skos:definition %s , %s ;\n  skos:notation \"%s\"", t, q(tko[t],"ko"), q(ten[t],"en"), q(tdk[t],"ko"), q(tde[t],"en"), t
      m=split(kids[t], K, " "); s=""; for (j=1;j<=m;j++) if (K[j]!="") s=s (s!=""?" , ":"") K[j]
      if (s!="") printf " ;\n  skos:narrower %s", s
      print " .\n"
    }
    for (i=1;i<=n;i++) { mt=mts[i]; split(mt, P, "/")
      printf "%s a skos:Concept ;\n  skos:inScheme mime: ;\n  skos:broader mime:%s ;\n  skos:prefLabel %s , %s ;\n", loc(mt), P[1], q(mt,"ko"), q(mt,"en")
      if (mt in ako) { a=""; k=split(ako[mt],A,"|"); for (j=1;j<=k;j++) a=a (a!=""?" , ":"") q(A[j],"ko")
        k=split(aen[mt],A,"|"); for (j=1;j<=k;j++) a=a " , " q(A[j],"en"); printf "  skos:altLabel %s ;\n", a; used[mt]=1 }
      if (mt in hid) { h=""; k=split(hid[mt],A,"\n"); for (j=1;j<=k;j++) if (A[j]!="" && A[j]!=mt) h=h (h!=""?" , ":"") q(A[j],"en"); if (h!="") printf "  skos:hiddenLabel %s ;\n", h }
      printf "  skos:notation \"%s\" .\n\n", mt
    }
    for (x in ako) if (!(x in used)) print "# 별칭 대상 없음: " x > "/dev/stderr"
    for (x in hid) if (!(tolower(x) in seen)) print "# 대체 대상 없음: " x > "/dev/stderr"
    print "# mime concepts=" n+tn " (top " tn ") obsolete-dropped=" dropped+0 > "/dev/stderr"
  }' tools/lists/mime.toplevel.tsv tools/lists/mime.altlabels.tsv "$dir"/*.csv > "$out"
