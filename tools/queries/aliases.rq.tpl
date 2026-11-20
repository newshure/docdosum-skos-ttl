# Wikidata 별칭(skos:altLabel, ko·en): 코드 속성 __P__ 를 가진 항목. build-codes.sh 가 거른다.
PREFIX wdt: <http://www.wikidata.org/prop/direct/>
PREFIX skos: <http://www.w3.org/2004/02/skos/core#>
SELECT ?item ?alias WHERE {
  ?item wdt:__P__ ?code ; skos:altLabel ?alias .
  FILTER(LANG(?alias)="ko" || LANG(?alias)="en")
}
