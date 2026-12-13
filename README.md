# 글결 · Geulgyeol

내 글씨의 결을 다듬는 한글·영문 손글씨 연습 앱입니다.

SwiftUI와 PencilKit으로 만든 iPad 앱(iPadOS 17 이상)으로, 기초 획부터 문장 필사까지 연습하고 기록을 남길 수 있습니다. 번들 ID는 `app.geulgyeol.ios`입니다.

## 주요 기능

- 한글·영문 기초 및 문장 연습
- 직접 입력한 문장으로 자유 연습
- 다양한 연습 글꼴과 글꼴 가져오기
- 연습지와 가이드 설정
- Apple Pencil 및 터치 필기
- 연습 기록 갤러리

## 실행

1. Xcode에서 `HanhoekNote.xcodeproj`를 엽니다.
2. `HanhoekNote` 스킴과 iPadOS 17 이상 iPad 시뮬레이터 또는 기기를 선택합니다.
3. 실행합니다. 실제 기기에서는 본인의 개발 팀으로 서명을 설정합니다.

## 구성

- `HanhoekNote/`: 앱 소스와 리소스
- `HanhoekNote.xcodeproj/`: Xcode 프로젝트
- `.doan/`: 디자인 시안, 가이드 및 디자인 작업 리소스
- `docs/research/`: 필사 콘텐츠 조사 문서
- `store/`: App Store 등록 정보(`listing.md`)와 출시 체크리스트(`release-checklist.md`)
- `site/`: 소개 · 개인정보 처리방침 · 지원 페이지. `main`에 올리면 GitHub Actions(`.github/workflows/pages.yml`)가 GitHub Pages에 올립니다: <https://hye-ung97.github.io/geulgyeol/>

프로젝트 내부 이름은 현재 `HanhoekNote`이며 앱 이름은 **글결(Geulgyeol)**입니다. 포함된 앱 글꼴의 라이선스 안내는 `HanhoekNote/Resources/Fonts/OFL.txt`를 참고하세요.
