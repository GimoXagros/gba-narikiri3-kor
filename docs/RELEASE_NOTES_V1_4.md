나리키리 던전 3 한국어 패치 v1.4 정식판을 공개합니다.

몬스터 도감에서 항목을 바꾸면 설명이 표시되기까지 4프레임이 걸렸습니다. 이제는 2프레임이면 됩니다. 아이템과 의상, 상점 목록에서도 이전 설명이 남는 시간을 줄였습니다.

마오 상점에서 오렌지 구미 두 개를 팔면 실제로 받는 25갈드가 화면에도 정확히 표시됩니다. 마오 상점과 나리키리 샵에서 판매 대금을 전부 받을 수 없으면 거래를 취소하고 물품을 그대로 보관합니다.

[v1.4 개발 기록 (한국어)](https://gimoxagros.tistory.com/92?lang=ko) · [v1.4 Development Notes (English)](https://gimoxagros.tistory.com/95)

일본판 원본에 한 번만 적용하세요. 실기 검수는 아직 진행하지 않았습니다.

## v1.3a부터 v1.3c까지의 변경 사항

v1.4는 v1.3a·v1.3b·v1.3c의 변경 사항을 모두 포함합니다. 세 시험판의 개별 배포는 종료했습니다.

- **v1.3a** 일반 대화에서 단어 사이의 공백을 12픽셀에서 6픽셀로 줄이고 화면 폭에 맞춰 줄을 나눴습니다. 페이지와 대기 순서는 유지하고 필드 명령, 시스템 메뉴, 남은 턴 표시 등 그림 22개를 다듬었습니다.
- **v1.3b** 아이템 설명과 몬스터 도감, 안내문과 인물 소개에도 반각 공백과 표시 폭에 맞춘 줄바꿈을 적용했습니다. 목록에 이름을 표시할 때만 간격을 조정해 저장된 이름과 입력 키보드의 정렬을 유지했습니다.
- **v1.3c** 목록을 빠르게 넘길 때 앞뒤 줄의 한글이 섞이던 문제를 고쳤습니다. 화면에 남은 글자와 버튼·기호가 쓰는 타일을 새 글자가 덮어쓰지 않도록 했습니다.

[버전별 변경 내역](https://github.com/GimoXagros/gba-narikiri3-kor/blob/main/CHANGELOG.md) · [프롤로그와 전투 영상](https://gimoxagros.github.io/project-portal/?lang=ko#/project/gba-narikiri3-kor)

## 적용 방법

- [포털 웹 패처](https://gimoxagros.github.io/project-portal/?lang=ko#/project/gba-narikiri3-kor)에서 v1.4를 선택하거나 [패치 ZIP](https://github.com/GimoXagros/gba-narikiri3-kor/releases/download/v1.4/ND3_Korean_v1.4.zip)을 새 폴더에 풀어 사용하세요. 일본판 B3TJ 원본이 필요합니다. 플레이하던 저장 파일은 먼저 백업해 주세요.
- RC1과 결과 ROM이 같습니다. RC1을 사용 중이라면 다시 패치할 필요가 없습니다.
- 결과 ROM은 16 MiB이며 SHA-256은 `34fbde0b2685cfb9f167c24ac8873d5146648c0c59f85c77eb2fbe88820fb8d4`입니다.

## 검증 범위

mGBA와 VBA Next에서 몬스터 도감 전환 716회와 첫 저장·재실행을 확인했습니다. 위 프레임 수는 입력부터 설명이 바뀔 때까지 측정한 값입니다. VBA Next에서 체스터 제작 메뉴의 아래쪽 화살표가 한 프레임 먼저 사라진 경우가 있었고 다음 프레임부터 같았습니다. 처음부터 엔딩까지의 연속 플레이는 확인하지 않았습니다.

[적용 안내](https://github.com/GimoXagros/gba-narikiri3-kor/blob/v1.4/docs/RELEASE_README_V1_4.md) · [검증 기록](https://github.com/GimoXagros/gba-narikiri3-kor/blob/v1.4/docs/FINAL_VALIDATION_V1_4.md)
