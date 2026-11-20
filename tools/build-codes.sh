#!/usr/bin/env bash
# 공통코드 SKOS 생성기: 공식 코드 목록(구성원) + Wikidata(CC0) 이름·설명 -> Turtle
# 사용: build-codes.sh <name> <prefix> <공식목록.txt> <wikidata raw.tsv> <머리 .ttl> <출력 .ttl> [overrides.tsv]
#  overrides.tsv (TAB): 코드  QID  한국어이름  영어이름   — 비운 칸은 자동값 유지.
#   QID 를 주면 그 항목으로 잇는다 (raw 에 없으면 이름 칸을 반드시 채운다). 이름을 주면 그 이름을 쓴다.
set -euo pipefail
name=$1 pfx=$2 list=$3 raw=$4 head=$5 out=$6 ovr=${7:-/dev/null}
[ -f "$ovr" ] || ovr=/dev/null
awk -F'\t' -v pfx="$pfx" -v HEAD="$head" -v name="$name" '
  function lit(s, l) { return "\"" s "\"@" l }   # 보정 이름에는 따옴표·역슬래시를 쓰지 않는다
  FILENAME==ARGV[1] { gsub(/\r/,""); if ($0!="") ok[$0]=1; next }
  FILENAME==ARGV[2] { gsub(/\r/,""); if ($1=="" || $1~/^#/) next
    if ($2!="") oq[$1]="http://www.wikidata.org/entity/" $2
    if ($3!="") ok_ko[$1]=lit($3,"ko"); if ($4!="") ok_en[$1]=lit($4,"en"); next }
  FNR==1 { next }
  {
    c=$1; gsub(/"/,"",c); if (!(c in ok)) next
    it=$2; gsub(/[<>]/,"",it)
    s=$7+0; if ($8 !~ /true/) s+=1000000; if ((c in oq) && oq[c]==it) s+=100000000
    if (!(c in best) || s>best[c]) { best[c]=s; I[c]=it; KO[c]=$3; EN[c]=$4; KD[c]=$5; ED[c]=$6 }
  }
  END {
    while ((getline l < HEAD) > 0) print l
    m=asorti(ok, ks)
    printf "\n%s: skos:hasTopConcept", pfx
    for (i=1;i<=m;i++) printf "%s %s:%s", (i>1?" ,":""), pfx, ks[i]
    print " .\n"
    miss=0
    for (i=1;i<=m;i++) { c=ks[i]
      if ((c in oq) && I[c]!=oq[c]) { I[c]=oq[c]; KO[c]=""; EN[c]=""; KD[c]=""; ED[c]="" }
      if (c in ok_ko) KO[c]=ok_ko[c]; if (c in ok_en) EN[c]=ok_en[c]
      if (I[c]=="") { print "# 누락: " c > "/dev/stderr"; miss++; continue }
      printf "%s:%s a skos:Concept ;\n  skos:inScheme %s: ;\n  skos:topConceptOf %s: ;\n", pfx, c, pfx, pfx
      lab=""; if (KO[c]!="") lab=KO[c]; if (EN[c]!="") lab=lab (lab!=""?" , ":"") EN[c]
      if (lab!="") printf "  skos:prefLabel %s ;\n", lab
      d=""; if (KD[c]!="") d=KD[c]; if (ED[c]!="") d=d (d!=""?" , ":"") ED[c]
      if (d!="") printf "  skos:definition %s ;\n", d
      printf "  skos:notation \"%s\" ;\n  skos:exactMatch <%s> .\n\n", c, I[c]
      if (KO[c]=="") print "# 한국어 이름 없음: " c " " EN[c] > "/dev/stderr"
    }
    print "# " name " concepts=" m " missing=" miss > "/dev/stderr"
  }' "$list" "$ovr" "$raw" > "$out"
