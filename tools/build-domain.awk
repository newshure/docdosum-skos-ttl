# 분야별 목록(들여쓰기) -> SKOS Turtle. 사용: build-domains.sh 참고 (gawk 전용)
# 변수: names=이미 쓰는 이름(소문자, 한 줄에 하나), outdir, headdir, report
function trim(s){gsub(/^[ \t\r]+|[ \t\r]+$/,"",s);return s}
function esc(s){gsub(/\\/,"\\\\",s);gsub(/"/,"\\\"",s);return s}
function slug(s){s=tolower(s);gsub(/c\+\+/,"c-plus-plus",s);gsub(/c#/,"c-sharp",s);if(s==".net")s="dotnet";gsub(/é/,"e",s);gsub(/[^a-z0-9]+/,"-",s);gsub(/^-|-$/,"",s);return s}
function die(m){print "ERROR " m > "/dev/stderr";bad=1}
function add(id,ko,en,par,al,note,no,  k){k=S":"id;if(k in KO){die(S": 같은 id "id);return};N[S]++;ORD[S,N[S]]=id;KO[k]=ko;EN[k]=en;PAR[k]=par;AL[k]=al;NOTE[k]=note;NOT[k]=no;KID[S":"par]=KID[S":"par] (KID[S":"par]?" , ":"") P[S]":"id
  if(tolower(ko) in PK)die("같은 한국어 이름 "ko" ("PK[tolower(ko)]" / "k")");PK[tolower(ko)]=k;USE[tolower(ko)][k]=1;USE[tolower(en)][k]=1}
function link(k,iri,close_){MAP[k]=MAP[k] sprintf("  skos:%s <%s> ;\n",close_?"closeMatch":"exactMatch",iri);nmap[S]++; if(!close_){if((S,iri) in SEEN)die("같은 원본에 exactMatch 두 번 "iri" "k" "SEEN[S,iri]);SEEN[S,iri]=k}}
function anc(x,y,  s){s=substr(x,1,index(x,":"));while(PAR[x]!=""){x=s PAR[x];if(x==y)return 1};return 0}
function maps(k,m,en,  a,n,i,t,c,x){
  if(S=="it-technology"&&m==""){x=tolower(en);gsub(/ /,"_",x);if(x in CSO)m="cso:"x;else noauto=noauto "\n  " en}
  if(m~/^~?w:/){c=sub(/^~/,"",m);t=substr(m,3);if(t in WD)link(k,"http://www.wikidata.org/entity/"WD[t],c);else die("Wikidata 없음 "t);return}
  n=split(m,a,/ +/);for(i=1;i<=n;i++){t=a[i];if(t==""||t=="-")continue;c=sub(/^~/,"",t)
    if(t=="w"){if(en in WD)link(k,"http://www.wikidata.org/entity/"WD[en],c);else die("Wikidata 없음 "en)}
    else if(t~/^cso:/){x=substr(t,5);if(!(x in CSO))die("CSO 없음 "x);link(k,"https://cso.kmi.open.ac.uk/topics/"x,c)}
    else if(t~/^coar:/)link(k,"http://purl.org/coar/resource_type/"substr(t,6),c)
    else if(t~/^dcmi:/)link(k,"http://purl.org/dc/dcmitype/"substr(t,6),c)
    else if(t~/^oa:/){x=substr(t,4,1);link(k,"https://openalex.org/"(x=="d"?"domains":x=="f"?"fields":"subfields")"/"substr(t,5),c);if(!c&&!NOT[k])NOT[k]=substr(t,5)}
    else if(t~/^oss:/){MAP[k]=MAP[k] "  dct:source <https://github.com/ecosyste-ms/oss-taxonomy/blob/main/" ossdir substr(t,5) ".yml> ;\n";nmap[S]++}
    else die("모르는 연결 "t" ("k")")}}
BEGIN{split("document-type:doctype it-technology:ittech software-function:swfn subject:subject industry:industry",z," ");for(i in z){split(z[i],y,":");P[y[1]]=y[2];nS=5}
  split("document-type it-technology software-function subject industry",SL," ")
  while((getline l<names)>0)TAKEN[l]=1
  while((getline l<(listdir"/wikidata.tsv"))>0)if(l!~/^#/){split(l,y,"\t");WD[y[1]]=y[2]}
  while((getline l<(listdir"/cso-used.txt"))>0)if(l!~/^#/)CSO[l]=1
  while((getline l<(listdir"/nace21.tsv"))>0)if(l!~/^#/){split(l,y,"\t");NP[y[1]]=y[2];NE[y[1]]=y[3]}}
FNR==1{S=FILENAME;sub(/.*\//,"",S);sub(/\.txt$/,"",S);delete ST}
/^#/||/^[ \t]*$/{next}
{ match($0,/^ */);d=RLENGTH/2;n=split($0,c,"|");for(i=1;i<=6;i++)c[i]=trim(c[i])
  if(S=="industry"){code=c[1];if(code~/^\+/){pid="n"tolower(gensub(/\./,"-","g",substr(code,2)));if(!((S":"pid) in KO)){die("상위 없음 "code);next};add(slug(c[4]),c[2],c[4],pid,c[3],"","");next};if(!(code in NE)){die("NACE 없음 "code);next};en=NE[code];if(code~/^[A-Z]$/){en=tolower(en);en=toupper(substr(en,1,1))substr(en,2);gsub(/goods - and/,"goods- and",en)}
    id=code;gsub(/\./,"-",id);id="n"tolower(id);p=NP[code];while(p!=""&&!((S":n"tolower(gensub(/\./,"-","g",p))) in KO))p=NP[p];pid=p==""?"":"n"tolower(gensub(/\./,"-","g",p));if(pid!=""&&tolower(EN[S":"pid])==tolower(en))en=en" (division "code")"
    add(id,c[2],en,pid,c[3],"",code);iid=code;gsub(/\./,"",iid);link(S":"id,"http://data.europa.eu/ux2/nace2.1/"iid,0);next}
  if(c[1]=="=")c[1]=c[2];if(c[1]==""||c[2]==""){die("이름 빔: "$0);next}
  id=slug(c[2]);if(d>0&&!((d-1) in ST)){die("들여쓰기 오류: "$0);next}
  ST[d]=id;for(i in ST)if(i+0>d)delete ST[i];add(id,c[1],c[2],d?ST[d-1]:"",c[4],c[5],"");if(c[6]!="")REL[S":"id]=c[6];maps(S":"id,c[3],c[2])}
END{ for(s in KO)PKK[s]=1
  # 별칭: 이미 쓰는 이름·다른 개념 이름과 겹치면 뺀다 (순서와 무관)
  for(k in AL){n=split(AL[k],a,";");for(i=1;i<=n;i++){t=trim(a[i]);if(t!="")USE[tolower(t)][k]=1}}
  # 연관(여섯째 칸): 영어 이름으로 같은 체계의 개념을 찾아 양쪽에 적는다. 조상·자손과는 이을 수 없다 (SKOS S27)
  for(k in REL){S=substr(k,1,index(k,":")-1);n=split(REL[k],a,";");for(i=1;i<=n;i++){t=S":"slug(trim(a[i]));if(!(t in KO)){die("연관 없음 "a[i]" ("k")");continue};if(t==k||anc(k,t)||anc(t,k)){die("조상·자손과 연관 "a[i]" ("k")");continue};RL[k][t]=1;RL[t][k]=1}}
  PROCINFO["sorted_in"]="@ind_str_asc"
  for(q=1;q<=5;q++){S=SL[q];f=outdir"/"S".ttl";p=P[S];h=headdir"/"S".ttl";printf "" > f
    while((getline l<h)>0){gsub(/__DATE__/,date,l);gsub(/__VERSION__/,ver,l);print l >> f}
    print "\n" p ": skos:hasTopConcept " KID[S":"] " ." >> f
    for(j=1;j<=N[S];j++){id=ORD[S,j];k=S":"id;print "\n"p":"id" a skos:Concept ;\n  skos:inScheme "p": ;" >> f
      if(PAR[k]=="")print "  skos:topConceptOf "p": ;" >> f;else print "  skos:broader "p":"PAR[k]" ;" >> f
      if(KID[k])print "  skos:narrower "KID[k]" ;" >> f
      if(k in RL){o="";for(t in RL[k]){o=o (o?" , ":"") p":"substr(t,index(t,":")+1);nrel[S]++};print "  skos:related "o" ;" >> f}
      if(NOT[k]!="")print "  skos:notation \""NOT[k]"\" ;" >> f
      o="";n=split(AL[k],a,";");delete dup;for(i=1;i<=n;i++){t=trim(a[i]);if(t=="")continue;lt=tolower(t);if((lt in TAKEN)||length(USE[lt])>1||lt==tolower(KO[k])||lt==tolower(EN[k])||(lt in dup)){print "alias "k" "t > report;continue};dup[lt]=1;o=o (o?" , ":"") "\"" esc(t) "\"" (t~/[가-힣]/?"@ko":"@en");nal[S]++}
      if(o)print "  skos:altLabel "o" ;" >> f
      if(NOTE[k]=="")NOTE[k]=PAR[k]==""?KO[k]" 전반을 다루는 자료":"'"KO[S":"PAR[k]]"' 가운데 "KO[k]" 관련 자료";
      if(length(USE[tolower(EN[k])])>1)print "en-dup "k" "EN[k] > report
      if(NOTE[k])print "  skos:scopeNote \""esc(NOTE[k])"\"@ko ;" >> f
      printf "%s",MAP[k] >> f
      print "  skos:prefLabel \""esc(KO[k])"\"@ko , \""esc(EN[k])"\"@en ." >> f
      if(tolower(KO[k]) in TAKEN)print "pref "k" "KO[k] > report}
      if(tolower(EN[k]) in TAKEN)print "pref-en "k" "EN[k] > report
    close(f);printf "%-18s 개념 %4d  연결 %4d  별칭 %4d  연관 %4d\n",S,N[S],nmap[S],nal[S],nrel[S]/2}
  if(noauto)print "CSO 자동 연결 없음:" noauto > report
  exit bad}
