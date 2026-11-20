#!/usr/bin/env bash
# 공통코드 SKOS 생성기: 공식 코드 목록(구성원) + Wikidata(CC0) 이름·설명·별칭 -> Turtle
# 사용: build-codes.sh <name> <prefix> <공식목록.txt> <raw.tsv> <머리.ttl> <출력.ttl> [overrides.tsv] [alias.tsv] [alias.exclude.txt]
#  overrides.tsv (TAB): 코드  QID  한국어이름  영어이름   — 비운 칸은 자동값 유지.
#   QID 를 주면 그 항목으로 잇는다 (raw 에 없으면 이름 칸을 반드시 채운다). 이름을 주면 그 이름을 쓴다.
#  alias.tsv: Wikidata 별칭 (item, "별칭"@lang) -> skos:altLabel. 거르기:
#   글자(한글·라틴) 없는 것, 1글자, 같은 개념의 prefLabel 과 같은 것(S13), 체계 안 다른 개념의 prefLabel 과 같은 것,
#   영문 2~3 글자(코드성), 체계 안 두 개념 이상에 붙은 것, exclude 파일의 줄 ("코드<TAB>별칭" 또는 "*<TAB>별칭").
set -euo pipefail
name=$1 pfx=$2 list=$3 raw=$4 head=$5 out=$6 ovr=${7:-/dev/null} ali=${8:-/dev/null} exc=${9:-/dev/null}
for v in ovr ali exc; do [ -f "${!v}" ] || eval "$v=/dev/null"; done
awk -F'\t' -v pfx="$pfx" -v HEAD="$head" -v name="$name" '
  function lit(s, l) { return "\"" s "\"@" l }   # 보정 이름에는 따옴표·역슬래시를 쓰지 않는다
  function key(x) { return tolower(x) }
  FILENAME==ARGV[1] { gsub(/\r/,""); if ($0!="") ok[$0]=1; next }
  FILENAME==ARGV[2] { gsub(/\r/,""); if ($1=="" || $1~/^#/) next
    if ($2!="") oq[$1]="http://www.wikidata.org/entity/" $2
    if ($3!="") ok_ko[$1]=lit($3,"ko"); if ($4!="") ok_en[$1]=lit($4,"en"); next }
  FILENAME==ARGV[3] { gsub(/\r/,""); if ($1=="" || $1~/^#/) next; ex[$1 SUBSEP key($2)]=1; next }
  FILENAME==ARGV[4] { if (FNR==1) next; it=$1; gsub(/[<>]/,"",it); al[it]=al[it] "\n" $2; next }
  FNR==1 { next }
  {
    c=$1; gsub(/"/,"",c); if (!(c in ok)) next
    it=$2; gsub(/[<>]/,"",it)
    s=$7+0; if ($8 !~ /true/) s+=1000000; if ((c in oq) && oq[c]==it) s+=100000000
    if (!(c in best) || s>best[c]) { best[c]=s; I[c]=it; KO[c]=$3; EN[c]=$4; KD[c]=$5; ED[c]=$6 }
  }
  END {
    m=asorti(ok, ks)
    for (i=1;i<=m;i++) { c=ks[i]
      if ((c in oq) && I[c]!=oq[c]) { I[c]=oq[c]; KO[c]=""; EN[c]=""; KD[c]=""; ED[c]="" }
      if (c in ok_ko) KO[c]=ok_ko[c]; if (c in ok_en) EN[c]=ok_en[c]
      if (KO[c]!="") pl[key(KO[c])]=c; if (EN[c]!="") pl[key(EN[c])]=c
    }
    # 별칭 후보 모으기
    for (i=1;i<=m;i++) { c=ks[i]; if (I[c]=="" || !(I[c] in al)) continue
      n=split(al[I[c]], A, "\n")
      for (j=2;j<=n;j++) { a=A[j]; k=key(a); v=a; sub(/"@[a-z-]+$/,"",v); sub(/^"/,"",v)
        if (v !~ /[A-Za-z가-힣]/ || length(v)<2) continue
        if (v ~ /^[A-Za-z]{2,3}$/) continue   # 코드성 별칭 (MKD·ae·CAD …): 코드는 skos:notation 에 있다
        if (k in pl) continue
        if (((c SUBSEP key(v)) in ex) || (("*" SUBSEP key(v)) in ex)) continue
        if ((c SUBSEP k) in seen) continue
        seen[c SUBSEP k]=1; owners[k]++; cand[c]=cand[c] "\n" a
      }
    }
    while ((getline l < HEAD) > 0) print l
    printf "\n%s: skos:hasTopConcept", pfx
    for (i=1;i<=m;i++) printf "%s %s:%s", (i>1?" ,":""), pfx, ks[i]
    print " .\n"
    miss=0; nal=0
    for (i=1;i<=m;i++) { c=ks[i]
      if (I[c]=="") { print "# 누락: " c > "/dev/stderr"; miss++; continue }
      printf "%s:%s a skos:Concept ;\n  skos:inScheme %s: ;\n  skos:topConceptOf %s: ;\n", pfx, c, pfx, pfx
      lab=""; if (KO[c]!="") lab=KO[c]; if (EN[c]!="") lab=lab (lab!=""?" , ":"") EN[c]
      if (lab!="") printf "  skos:prefLabel %s ;\n", lab
      alt=""; n=split(cand[c], A, "\n"); asort(A)
      for (j=1;j<=n;j++) if (A[j]!="" && owners[key(A[j])]==1) { alt=alt (alt!=""?" , ":"") A[j]; nal++ }
      if (alt!="") printf "  skos:altLabel %s ;\n", alt
      d=""; if (KD[c]!="") d=KD[c]; if (ED[c]!="") d=d (d!=""?" , ":"") ED[c]
      if (d!="") printf "  skos:definition %s ;\n", d
      printf "  skos:notation \"%s\" ;\n  skos:exactMatch <%s> .\n\n", c, I[c]
      if (KO[c]=="") print "# 한국어 이름 없음: " c " " EN[c] > "/dev/stderr"
    }
    print "# " name " concepts=" m " missing=" miss " altLabels=" nal > "/dev/stderr"
  }' "$list" "$ovr" "$exc" "$ali" "$raw" > "$out"
