# docdosum-skos-ttl

W3C SKOS 표준을 따르는 Turtle 개념체계 세트. 독도섬(docdosum) 태그 체계로 가져올 수 있고 다른 SKOS 도구에서도 쓸 수 있다.

## 구성

| 경로 | 내용 |
|---|---|
| vocab/foundation/ | 기초 공통코드: country(ISO 3166-1, 249), language(ISO 639-1, 183), currency(ISO 4217, 178), mime(IANA, 2,369), units(SI 브로슈어 v4.01, 59) |
| vocab/domains/ | 도메인별 체계 (예정) |
| vocab/mappings/ | 체계 간 매핑 (예정) |
| tools/ | 생성·검증 스크립트 |

## 규칙 요약

- 파일 1개 = skos:ConceptScheme 1개, 레이블 @ko + @en
- 네임스페이스: `https://vocab.theknowledges.net/skos/<체계>/` — 파일 머리의 `@prefix` 한 줄로 교체
- 외부 표준은 참고만 하고 자체 개념으로 만든 뒤 `skos:exactMatch` 로 원본에 잇는다
- prefLabel@ko 는 세트 전체에서 유일 (독도섬: 같은 이름 = 같은 태그)
- 모음 `( )`, 빈 노드 `[ ]`, `@base` 를 쓰지 않는다 (독도섬 파서 호환)

## 만들기·검증

```bash
tools/build.sh [--fetch] [버전]   # Wikidata 재질의는 --fetch
tools/validate.sh                 # 문법·SKOS SHACL·세트 규칙·독도섬 파서
```

필요: bash, gawk, curl, Java 21 (Jena 6.2.0 은 tools/fetch-tools.sh 가 temp/tools 로 받음), 선택: Go + docdosum 소스.

## 출처

이름·설명·별칭: Wikidata (CC0). 구성원: ISO 3166 / LoC ISO 639-2 RA / SIX ISO 4217 List One / IANA Media Types (CC0) / BIPM SI 브로슈어 9판 v4.01 (CC BY 4.0).

별칭은 넣는 순서와 무관하게 거른다: 영문 2~3자 코드성 별칭 제외, 세트 안에서 다른 개념의 이름과 겹치는 별칭 제외, 독도섬 제공 체계 초안의 이름(tools/lists/reserved-labels.txt)과 겹치는 별칭 제외.
