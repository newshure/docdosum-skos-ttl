# docdosum-skos-ttl

W3C SKOS 표준을 따르는 Turtle 개념체계 세트. 독도섬(docdosum) 태그 체계로 가져올 수 있고 다른 SKOS 도구에서도 쓸 수 있다.

## 구성

| 경로 | 내용 |
|---|---|
| vocab/foundation/ | 기초 공통코드: country(ISO 3166-1, 249), language(ISO 639-1, 183), currency(ISO 4217, 178), mime(IANA, 2,369), units(SI 브로슈어 v4.01, 59) |
| vocab/domains/ | 분야별 체계: document-type(문서·자료 유형, 102), it-technology(정보기술 분야~제품명, 1,327), software-function(소프트웨어 기능·형태·계층, 181), subject(학문·주제, 269), industry(산업, 240) |
| vocab/mappings/ | 체계 간 매핑 (예정) |
| tools/ | 생성·검증 스크립트 |

## 규칙 요약

- 파일 1개 = skos:ConceptScheme 1개, 레이블 @ko + @en
- 파일 맨 첫 줄은 키 `# docdosum-key: <이름>_<키>` (예: `# docdosum-key: 정보기술 분류_cfd18c97bb75`). 기준: docdosum `docs/development/ttl-key-rules.md`
  - 키: 소문자 16진수 12자리, 무작위로 한 번 만들어 `tools/headers/<체계>.ttl` 첫 줄에 고정 (`openssl rand -hex 6`). 이름·파일·IRI 를 바꿔도 키는 그대로, 체계를 갈라 새로 만들 때만 새 키
  - 이름 부분: 체계의 prefLabel@ko (사람이 알아보는 용도, 비교에 쓰지 않음, 100자 이하)
  - `tools/validate.sh` 가 모양·중복·이전 판(기본: 가장 최근 태그, `KEY_BASE=<ref>`)과 같은지 검사
- 네임스페이스: `https://vocab.theknowledges.net/skos/<체계>/` — 파일 머리의 `@prefix` 한 줄로 교체
- 외부 표준은 참고만 하고 자체 개념으로 만든 뒤 `skos:exactMatch` 로 원본에 잇는다
- prefLabel@ko 는 세트 전체에서 유일 (독도섬: 같은 이름 = 같은 태그)
- 모음 `( )`, 빈 노드 `[ ]`, `@base` 를 쓰지 않는다 (독도섬 파서 호환)

## 만들기·검증

```bash
tools/build.sh [--fetch] [버전]   # Wikidata 재질의는 --fetch
tools/build-domains.sh [버전]     # 분야별 체계 (tools/lists/domains/*.txt 에서 생성, 네트워크 불필요)
tools/validate.sh                 # 문법·SKOS SHACL·세트 규칙·독도섬 파서
```

필요: bash, gawk, curl, Java 21 (Jena 6.2.0 은 tools/fetch-tools.sh 가 temp/tools 로 받음), 선택: Go + docdosum 소스.

## 출처

이름·설명·별칭: Wikidata (CC0). 구성원: ISO 3166 / LoC ISO 639-2 RA / SIX ISO 4217 List One / IANA Media Types (CC0) / BIPM SI 브로슈어 9판 v4.01 (CC BY 4.0).

분야별 체계의 원천과 이용 조건 (각 파일의 dct:license · dct:source 참고):

| 파일 | 참고한 원천 | 파일 라이선스 |
|---|---|---|
| document-type | COAR Resource Types 3.2, DCMI Type Vocabulary (© DCMI, CC BY 4.0) | CC BY 4.0 |
| it-technology | Computer Science Ontology 3.5 (CC BY 4.0), Wikidata (CC0) | CC BY 4.0 |
| software-function | OSS Taxonomy 0.1.0 (CC0) | CC0 1.0 |
| subject | OpenAlex (CC0) | CC0 1.0 |
| industry | NACE Rev. 2.1 (© European Union, Eurostat. 한국어 이름은 비공식 번역) | Eurostat 재사용 조건 (출처·수정 표시) |

별칭은 넣는 순서와 무관하게 거른다: 영문 2~3자 코드성 별칭 제외, 세트 안에서 다른 개념의 이름과 겹치는 별칭 제외, 독도섬 제공 체계 초안의 이름(tools/lists/reserved-labels.txt)과 겹치는 별칭 제외.
