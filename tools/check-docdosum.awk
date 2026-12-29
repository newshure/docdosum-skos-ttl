# 독도섬 배포 체계 검사: docdosum TestShippedVocabs 의 규칙을 옮긴 것 (Go 없는 곳에서 미리 보기용)
#  모든 파일의 이름(ko·en, 대표·같은 뜻)이 서로 다른 개념에 겹치지 않고, 개념마다 쓰는 때(scopeNote·definition)가 있다.
# 사용: gawk -f tools/check-docdosum.awk <ttl ...>
function norm(s){gsub(/, /," · ",s);gsub(/,/,"·",s);gsub(/ +/," ",s);return length(s)>100?"":tolower(s)}
function flush(){if(cur!=""){n++;if(!note){print "쓰는 때 없음 " FN " " cur;bad++}};cur="";note=0}
FNR==1{flush();FN=FILENAME;sub(/.*\//,"",FN)}
/ a skos:Concept[ ;]/{flush();cur=$1}
cur!=""&&/skos:(scopeNote|definition)/{note=1}
cur!=""{s=$0;gsub(/skos:(scopeNote|definition|notation) "([^"\\]|\\.)*"(@[a-z]+)?( , "([^"\\]|\\.)*"@[a-z]+)*/,"",s)
  while(match(s,/"([^"\\]|\\.)*"@(ko|en)/)){t=substr(s,RSTART+1,RLENGTH-5);s=substr(s,RSTART+RLENGTH);k=norm(t);id=FN" "cur;if(k!=""){if((k in O)&&O[k]!=id){print "이름 겹침 \"" t "\": " O[k] " / " id;bad++}else O[k]=id}}}
END{flush();print "개념 " n ", 문제 " bad+0;exit bad>0}
