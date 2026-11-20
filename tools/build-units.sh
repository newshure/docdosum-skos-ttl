#!/usr/bin/env bash
# 단위 체계: tools/lists/units.tsv (사람이 관리) -> SKOS. 상위 '-' = topConcept. 기호 -> skos:notation, QID -> exactMatch.
# definition: 묶음 개념은 설명 그대로, 단위는 "<양>의 단위" / "unit of <quantity>".
# 사용: build-units.sh <머리.ttl> <출력.ttl>
set -euo pipefail
cd "$(dirname "$0")/.."
gawk -F'\t' -v HEAD="$1" '
  /^#/ || NF<8 { next }
  { n++; id[n]=$1; up[n]=$2; sym[n]=$3; q[n]=$4; ko[n]=$5; en[n]=$6; qk[n]=$7; qe[n]=$8
    kids[$2]=kids[$2] " unit:" $1
    if ($2=="-") tops=tops (tops!="" ? " ," : "") " unit:" $1 }
  END {
    while ((getline l < HEAD) > 0) print l
    print "\nunit: skos:hasTopConcept" tops " .\n"
    for (i=1;i<=n;i++) {
      printf "unit:%s a skos:Concept ;\n  skos:inScheme unit: ;\n", id[i]
      if (up[i]=="-") print "  skos:topConceptOf unit: ;"; else printf "  skos:broader unit:%s ;\n", up[i]
      if (kids[id[i]]!="") { s=kids[id[i]]; sub(/^ /,"",s); gsub(/ /," , ",s); printf "  skos:narrower %s ;\n", s }
      printf "  skos:prefLabel \"%s\"@ko , \"%s\"@en ;\n", ko[i], en[i]
      if (q[i]=="-") printf "  skos:definition \"%s\"@ko , \"%s\"@en", qk[i], qe[i]
      else printf "  skos:definition \"%s의 단위\"@ko , \"unit of %s\"@en", qk[i], qe[i]
      if (sym[i]!="-") printf " ;\n  skos:notation \"%s\"", sym[i]
      if (q[i]!="-") printf " ;\n  skos:exactMatch <http://www.wikidata.org/entity/%s>", q[i]
      print " .\n"
    }
    print "# units concepts=" n > "/dev/stderr"
  }' tools/lists/units.tsv > "$2"
