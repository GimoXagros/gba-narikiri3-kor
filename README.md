# 테일즈 오브 더 월드 나리키리 던전 3 한국어화

<p align="center">
  <img src="logo.png" alt="테일즈 오브 더 월드 나리키리 던전 3 한국어화 프로젝트 로고" width="480">
</p>

## [v1.4 정식판](https://github.com/GimoXagros/gba-narikiri3-kor/releases/tag/v1.4)

짜알님의 한국어화 1.1을 바탕으로 Xagros가 번역과 화면 표시를 다듬은 Game Boy Advance용 한국어 패치입니다.

**[웹에서 패치하기](https://gimoxagros.github.io/project-portal/?lang=ko#/project/gba-narikiri3-kor)** · **[패치 ZIP 받기](https://github.com/GimoXagros/gba-narikiri3-kor/releases/download/v1.4/ND3_Korean_v1.4.zip)** · [적용 안내](docs/RELEASE_README_V1_4.md)

| 프롤로그 | 필드 명령 | 전투 |
|:---:|:---:|:---:|
| ![브라운 박사의 설명](docs/images/v1.4/prologue.png) | ![로이드 팀의 전술 메뉴](docs/images/v1.4/field.png) | ![전투 중 파이어볼 발동](docs/images/v1.4/battle.png) |

[프로젝트 포털에서 v1.4 프롤로그와 전투 영상 보기](https://gimoxagros.github.io/project-portal/?lang=ko#/project/gba-narikiri3-kor)

### 시작하기

1. 게임 안에서 저장한 파일을 별도 폴더에 백업하세요. 에뮬레이터의 강제 저장 상태는 버전 간에 옮기지 마세요.
2. **일본판 B3TJ 원본(16 MiB)**에 웹 패처 또는 ZIP에 든 적용기로 v1.4를 한 번만 적용하세요. 이전 한국어판에 덧씌우지 마세요.
3. 새 파일로 실행하세요. RC1과 v1.4의 결과 ROM은 동일하므로 RC1 사용자는 다시 적용할 필요가 없습니다.

<details>
<summary>일본판과 한국어판 파일 확인하기 (SHA-256)</summary>

| 확인할 파일 | SHA-256 |
|---|---|
| 일본판 16 MiB | `d083d66b818b1353a449af7f1dd4232b490c254a4107951a3749973d03a0a394` |
| 누적 BPS | `b927490a46428645fabe8443b030864ed1705e77b8cd35efb321e12a667cc9ec` |
| 적용 후 16 MiB | `34fbde0b2685cfb9f167c24ac8873d5146648c0c59f85c77eb2fbe88820fb8d4` |

</details>

## v1.3에서 달라진 점

v1.4는 v1.3a·v1.3b·v1.3c의 변경 사항을 모두 포함합니다. 세 시험판의 개별 배포는 종료했습니다.

- **v1.3a** 일반 대화에서 단어 사이의 공백을 12픽셀에서 6픽셀로 줄이고 화면 폭에 맞춰 줄을 나눴습니다. 페이지와 대기 순서는 유지하고 필드 명령, 시스템 메뉴, 남은 턴 표시 등 그림 22개를 다듬었습니다.
- **v1.3b** 아이템 설명과 몬스터 도감, 안내문과 인물 소개에도 반각 공백과 표시 폭에 맞춘 줄바꿈을 적용했습니다. 목록에 이름을 표시할 때만 간격을 조정해 저장된 이름과 입력 키보드의 정렬을 유지했습니다.
- **v1.3c** 목록을 빠르게 넘길 때 앞뒤 줄의 한글이 섞이던 문제를 고쳤습니다. 화면에 남은 글자와 버튼·기호가 쓰는 타일을 새 글자가 덮어쓰지 않도록 했습니다.
- **v1.4** mGBA와 VBA Next에서 몬스터 도감의 설명이 바뀌기까지 걸린 시간은 716회 모두 4프레임에서 2프레임으로 줄었습니다. 아이템·의상·상점 등 10개 목록에서도 2,832회 중 1,383회가 3프레임에서 2프레임으로 줄었습니다.

일본판에서도 발생하던 상점 오류 두 가지를 수정했습니다. 마오 상점에서 오렌지 구미 두 개를 팔 때 표시 금액이 실제 지급액인 25갈드와 일치합니다. 마오 상점과 나리키리 샵에서 판매 후 소지금이 9,999,999갈드를 넘으면 거래가 취소되고 물품이 그대로 남습니다.

[전체 변경 내역](CHANGELOG.md) · [검증 기록](docs/FINAL_VALIDATION_V1_4.md) · [소스 빌드](docs/BUILDING.md)

[v1.4 개발 기록 (한국어)](https://gimoxagros.tistory.com/92?lang=ko) · [v1.4 Development Notes (English)](https://gimoxagros.tistory.com/95)

### 검증 범위와 제작 정보

mGBA와 VBA Next에서 목록 이동, 전투, 상점 거래, 첫 저장 후 재실행을 확인했습니다. v1.4의 실기 검수와 처음부터 엔딩까지의 연속 플레이는 아직 확인하지 않았습니다. VBA Next에서 체스터 제작 메뉴의 아래쪽 화살표가 한 프레임 먼저 사라진 사례가 있습니다.

[제작자·출처와 라이선스](CREDITS.md) · [문제 제보](https://github.com/GimoXagros/gba-narikiri3-kor/issues)

로고는 Xagros가 제공한 원본을 그대로 사용했습니다. 게임과 원본 도안의 권리는 각 권리자에게 있습니다. ROM, BIOS, 개인 저장 파일은 배포하지 않습니다.
