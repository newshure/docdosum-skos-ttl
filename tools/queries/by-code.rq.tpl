# Wikidata 에서 코드 속성 __P__ 을 가진 모든 항목: 코드·항목·이름(ko,en)·설명(ko,en)·sitelinks·종료여부.
# 고르기는 tools/build-codes.sh 가 한다 (공식 목록 안의 코드만, 활성 우선, sitelinks 많은 순, overrides 우선).
PREFIX wdt: <http://www.wikidata.org/prop/direct/>
PREFIX wikibase: <http://wikiba.se/ontology#>
PREFIX schema: <http://schema.org/>
PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>
SELECT ?code ?item ?ko ?en ?kodesc ?endesc ?sl ?ended WHERE {
  ?item wdt:__P__ ?code ; wikibase:sitelinks ?sl .
  BIND(EXISTS { ?item wdt:P576 ?d1 } || EXISTS { ?item wdt:P582 ?d2 } AS ?ended)
  OPTIONAL { ?item rdfs:label ?ko FILTER(LANG(?ko)="ko") }
  OPTIONAL { ?item rdfs:label ?en FILTER(LANG(?en)="en") }
  OPTIONAL { ?item schema:description ?kodesc FILTER(LANG(?kodesc)="ko") }
  OPTIONAL { ?item schema:description ?endesc FILTER(LANG(?endesc)="en") }
}
