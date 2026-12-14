# 글결 1.0 출시 체크리스트

등록할 글은 [listing.md](listing.md)에 있어요. 위에서부터 차례로 진행해요.

## 1. 앱 설정 (끝남)

- [x] **iPad 전용**: `TARGETED_DEVICE_FAMILY = 2`. iPhone에서는 홈 화면이 오른쪽으로 잘리고 버튼 글자가 세로로 깨져서 1.0에서는 뺐어요. iPhone 지원은 나중에 업데이트로 더할 수 있어요.
- [x] **번들 ID**: `com.hanhoek.note.hyung` → `app.geulgyeol.ios` (멍타임 `app.mongtime.ios`와 같은 형식). 예전 ID로 설치한 개발용 앱의 기록은 새 앱으로 넘어오지 않아요.
- [x] **개인정보 매니페스트** `HanhoekNote/PrivacyInfo.xcprivacy`: 추적 없음, 수집 데이터 없음, UserDefaults 사용 사유 `CA92.1`(앱 자체 설정 저장).
- [x] **수출 규정**: Info.plist `ITSAppUsesNonExemptEncryption = NO`. 업로드할 때마다 암호화 질문을 받지 않아요.
- [x] **버전**: Info.plist가 빌드 설정의 `MARKETING_VERSION`(1.0) · `CURRENT_PROJECT_VERSION`(지금 3)을 따라요. 다시 올릴 때마다 Xcode의 Build 숫자를 하나씩 올려요.
- [x] **앱 정보 화면** (`Views/AppInfoSheetView.swift`): 개인정보 처리방침 · 지원 · 문의 메일 · 글귀 출처 · 글꼴 라이선스. 심사 지침 5.1.1에 따라 앱 안에서도 개인정보 처리방침에 갈 수 있어야 해요. 가로는 사이드바의 ‘앱 정보’, 세로는 홈 상단 ⓘ 버튼.
- [x] **글꼴 라이선스**: 21종 모두 SIL OFL 1.1(파일 안의 메타데이터로 확인). `Resources/Fonts/OFL.txt`에 21종 저작권 표시를 모두 적었어요(전에는 고운바탕만 있었어요).
- [x] **글귀 저작권**: Robert Frost 「Stopping by Woods」(1923)는 미국에서는 저작권이 끝났지만 작가가 1963년에 사망해서 한국 · EU에서는 2033년까지 보호돼요. 셰익스피어 소네트 18번으로 바꿨어요. 나머지 한국 작가(윤동주 · 이효석 · 김유정 · 이육사 · 김영랑 · 김소월 · 정지용)는 모두 1950년이나 그 전에 사망해서 보호 기간이 끝났고, 영어 작품(셰익스피어 · 워즈워스 · 에머슨 · 소로 · 디킨슨)은 모두 1900년 이전 작품이에요.
- [x] **번역문 다시 쓰기**: 『논어』 · 『도덕경』 · 에머슨 문장 5개를 출처가 분명하지 않은 번역 대신 원문에서 새로 옮겼어요. 출처가 불분명한 영어 명언 하나는 소로 『월든』의 "Simplify, simplify."로 바꿨어요. 근거는 [docs/content-sources.md](../docs/content-sources.md).
- [x] **좁은 창 대응**: Split View · Slide Over · 창 크기 조절로 좁아진 창(320pt까지)에서도 화면이 깨지지 않아요. 사이드바는 가로 1000pt 이상인 창에서만 써요. 시뮬레이터에서 320 · 375 · 507 · 600 · 744 · 834pt 폭, 800×600 · 1000×700 창으로 확인했어요.
- [x] Release 빌드: 경고 없이 성공 (Xcode 27.2).

## 2. 웹페이지 (개인정보 처리방침 · 지원)

`site/`의 `index.html` · `privacy.html` · `support.html`을 GitHub Actions(`.github/workflows/pages.yml`)가 GitHub Pages에 올려요. 멍타임과 같은 방식이에요.

- [x] 저장소를 공개로 전환 (비공개 저장소에서는 유료 플랜이어야 Pages를 쓸 수 있어요)
  `gh repo edit hye-ung97/geulgyeol --visibility public --accept-visibility-change-consequences`
- [x] Pages 소스를 GitHub Actions로 설정
  `gh api -X POST repos/hye-ung97/geulgyeol/pages -f build_type=workflow`
- [x] `main`에 푸시한 뒤 아래 세 주소가 열리는지 확인 (2026-12-14 배포 확인)
  - https://hye-ung97.github.io/geulgyeol/
  - https://hye-ung97.github.io/geulgyeol/privacy.html
  - https://hye-ung97.github.io/geulgyeol/support.html

## 3. App Store Connect

- [x] **App ID** `app.geulgyeol.ios` 등록 (설명 "Geulgyeol", 추가 기능 없음).
- [x] **신규 앱**: iOS · 이름 `글결: 손글씨 연습`(‘글결’은 이미 사용 중) · 한국어 · `app.geulgyeol.ios` · SKU `geulgyeol-ios` · 전체 액세스. Apple ID 6846897828.
- [x] **앱 정보**: 부제, 카테고리(교육 / 라이프스타일), 콘텐츠 권한(예), 영어(미국) 현지화(이름 `Geulgyeol`, 부제).
- [x] **앱이 수집하는 개인정보**: 개인정보 처리방침 URL, ‘데이터를 수집하지 않음’, 게시함.
- [x] **연령 등급** 설문: 모든 항목 ‘없음’ → 4+.
- [x] **가격 및 사용 가능 여부**: 무료, 147개 국가 · 지역(EU 27개국 · 중국 본토 제외), Apple Silicon Mac 판매 안 함.
- [x] **버전 1.0** (한국어 · 영어): 프로모션 텍스트 · 설명 · 키워드 · 지원 URL · 마케팅 URL · 저작권, 심사 연락처(멍타임과 같음). 심사 메모와 영상은 6단계에서 넣었어요.
- 앱 규정 준수의 ‘보안 평가 · AI 생성 콘텐츠(중국 본토)’는 중국 본토를 판매 국가에서 빼서 해당 없어요.

## 4. 스크린샷 (iPad 13형)

2064×2752(세로) 또는 2752×2064(가로) PNG, 1~10장, **알파 채널 없이**(시뮬레이터 스크린샷은 알파가 있어서 불투명 PNG로 바꿔야 해요). 13형 시뮬레이터(iPad Pro 13-inch)에서 찍으면 그대로 이 크기예요. 실제 기기 13형 iPad에서 찍어도 같아요.

- [x] 13형 시뮬레이터로 7장 촬영 · 알파 제거 (2026-12-14): `store/screenshots/ipad-13/01~07`. 디버그 실행 옵션 `-debugSection` · `-debugSheet` · `-debugLanguage`로 화면을 열어 찍었어요.
- [x] App Store Connect 한국어(기본 언어) · iPad 13형 칸에 7장 업로드. 영어(미국)는 따로 올리지 않아 기본 언어 스크린샷이 쓰여요(영어 화면 스크린샷은 선택 사항).
심사 지침 2.3.3: 실제로 앱을 쓰는 화면이어야 해요(타이틀 화면이나 스플래시만 있으면 안 돼요). 획이 들어간 연습 화면이 잘 보이게 찍어요.

- [x] **홍보 이미지 8장** (2026-12-14): doan 캔버스 `.doan/canvases/store-promo.html`에서 만들었어요. 가로 4장(2752×2064) · 세로 4장(2064×2752)을 번갈아 놓았고, `store/screenshots/ipad-13-promo/`에 PNG(알파 없음)로 뽑았어요.
  - 화면은 13형 시뮬레이터에서 찍은 실제 앱 화면이에요. 가로 화면은 `-debugWindow 1032x774`로 가로 배치를 그려 창 안만 잘랐어요(Xcode 27에는 따로 여는 Simulator 앱이 없어 기기를 돌릴 수 없었어요).
  - 화면 속 손글씨는 앱 글꼴(나눔손글씨 펜 · Dancing Script)을 글자마다 흔들어 그린 예시예요. 가이드와 같은 글꼴 · 크기 · 자간으로 맞췄어요.
  - 2026-12-14 재제출 때 한국어 iPad 13형 칸의 스크린샷 7장을 이 8장으로 바꿨어요(지운 7장은 자산 보관함에 남아 있어요).
- [x] **영어 홍보 이미지 8장** (2026-12-14): `.doan/canvases/store-promo-en.html` → `store/screenshots/ipad-13-promo-en/`. 2026-12-14 재제출 때 영어(미국) 스토어의 iPad 13형 칸에 올렸어요.
  - 시뮬레이터 언어를 영어로 바꿔 앱 화면도 영어로 찍었어요(찍은 뒤 한국어로 되돌렸어요).
  - 영어 연습 홈의 ‘Planner & Dates’ 카드 설명과 영어 커리큘럼 두 곳에 있던 다른 앱 이름(GoodNotes · 굿노트)은 빌드 3에서 일반적인 말로 바꿨어요(`HomeView.swift`, `PracticeCurriculum.swift`). 앱 안에 다른 회사 상표를 쓰지 않아요(심사 지침 5.2.1).

추천 순서:
1. 연습 화면: 오늘의 문장을 Apple Pencil로 쓰고 있는 모습
2. 긴 글 필사: 「별 헤는 밤」 같은 시를 한 연 쓰는 중
3. 홈: 오늘의 5분 필사와 추천 코스
4. 기초 획 · 받침 균형 코스 목록
5. 글꼴 관리: 한글 13종 · 영문 8종 미리보기
6. 연습 기록 갤러리: 전/후 비교
7. 영어 모드: 4선 가이드와 필기체

## 5. 업로드와 실기기 테스트

- [x] 변경 사항 커밋 · 푸시
- [x] **빌드 1.0 (1) 업로드** (2026-12-14): 처리 완료 · ‘제출 준비 완료’, 버전 1.0에 연결. 심사 정보의 ‘로그인 필요’는 끔.
- [x] **TestFlight 내부 그룹** ‘개발자 테스트’(자동 배포 켬)에 계정 소유자를 테스터로 초대. iPad에서 TestFlight 앱을 열고 초대를 수락하면 설치돼요.
- [x] **빌드 1.0 (2)** (2026-12-14): 실기기 녹화 중 발견한 ‘가로로 쓰다가 세로로 돌리면 필기가 사라지는’ 버그 수정. 버전 1.0에 연결된 빌드를 2로 바꿨고, TestFlight 그룹에도 자동 배포됐어요. 심사 영상은 빌드 2로 찍어요.

다시 올릴 때는 `CURRENT_PROJECT_VERSION`(Build)을 하나 올린 뒤 아래 두 명령을 써요. Xcode에서 Product → Archive → Distribute App으로 해도 같아요.

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
ARCHIVE="$HOME/Library/Developer/Xcode/Archives/$(date +%F)/Geulgyeol.xcarchive"
xcodebuild -project HanhoekNote.xcodeproj -scheme HanhoekNote -configuration Release \
  -destination 'generic/platform=iOS' -archivePath "$ARCHIVE" -allowProvisioningUpdates archive
xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportOptionsPlist store/ExportOptions.plist \
  -exportPath build/export -allowProvisioningUpdates   # destination=upload: App Store Connect로 바로 올라가요
```

- [ ] TestFlight 내부 테스트로 **실제 iPad**에 설치해서 확인:
  - [ ] Apple Pencil 필기 · 필압, 손바닥 터치 무시 켜고 끄기, 손가락 입력
  - [ ] 가로 · 세로 회전, iPad mini 크기부터 13형까지
  - [ ] **창 크기 줄이기**(Split View · Slide Over · 창 크기 조절): 시뮬레이터에서는 확인했어요. 실제 iPad에서 창을 좁혔다 넓혔다 하며 필기 중인 획과 시트가 그대로인지 봐요.
  - [ ] 기록 저장 → 기록 갤러리 → ‘사진 앱에 저장’ 권한 팝업과 저장
  - [ ] 파일 앱에서 .ttf · .otf 글꼴 가져오기, 지우기
  - [ ] 긴 글 필사 진행 상황이 앱을 다시 열어도 남는지
  - [ ] 기기 언어를 영어로 바꿨을 때 화면 문구
  - [ ] 앱 정보 → 개인정보 처리방침 · 지원 · 메일 링크가 열리는지

## 6. 심사 제출

- [x] **심사 영상** (2026-12-14): iPad Air 11형(M4) · iPadOS 27.2 · 빌드 1.0 (2)로 iOS 기본 화면 기록. 홈 화면에서 앱을 실행하는 장면부터 시작해서 연습 화면 쓰기 · 글꼴 목록 · 가로↔세로 회전(필기 유지) · 기록 저장 · 시구와 속담 · 내 문장 · 앱 정보 · 기록 갤러리 · 긴 글 필사 · 영어 연습까지 담겼어요. 회전 구간은 똑바로 세우고 6.8MB로 줄였어요.
- [x] **앱 심사 정보**: 연락처, 로그인 필요 없음, 메모에 listing.md의 심사 메모(3,652자, 4,000자 제한), 영상 첨부. 저장 후 새로고침해서 남아 있는 것 확인.
- [x] **제출** (2026-12-14 오후 12:56): 심사에 추가 → 제출 초안(iOS 앱 1.0, 빌드 1.0 (2)) → 심사를 위해 제출. 상태 ‘심사 대기 중’. 심사는 최대 48시간이 걸리고 결과는 이메일로 와요. 승인되면 자동으로 출시돼요.
  - 처음 ‘심사에 추가’를 눌렀을 때 두 가지가 빠졌다고 막혔어요. 둘 다 채우고 새로고침해서 남아 있는 것을 확인했어요.
    - **콘텐츠 권한**(앱 정보): 앱을 만들 때 저장 오류가 나서 비어 있었어요. ‘예, 필요한 권한이 있음’으로 다시 설정.
    - **개인정보 처리방침 URL**(앱이 수집하는 개인정보): 현지화마다 따로 넣어야 해요. 영어(미국)에도 같은 주소를 넣었어요.
- [x] **다시 제출** (2026-12-14 오후 1:41): 첫 제출(오후 12:56)을 ‘제출 취소’하고, 아래를 바꾼 뒤 다시 제출했어요. 상태 ‘심사 대기 중’(첫 제출은 ‘삭제됨’).
  - **빌드 1.0 (3)**: GoodNotes · 굿노트 문구를 바꾼 빌드. 버전 1.0에 연결된 빌드를 2에서 3으로 바꿨어요.
  - **스크린샷**: 한국어 · 영어(미국) iPad 13형 칸에 홍보 이미지 8장씩(가로 · 세로 섞음).
  - **심사 메모**: 빌드 3으로 고치고, 영상은 빌드 2로 녹화했지만 빌드 3은 코스 설명 문구만 바뀌었다고 적었어요(3,779자).

## 남은 위험

- **앱 이름**: ‘글결’은 이미 다른 앱이 써서 스토어 이름은 ‘글결: 손글씨 연습’이에요. 홈 화면 이름은 ‘글결’ 그대로예요.
- **앱 아이콘**: 지금 아이콘은 `icon-4a-plus-ribbon` 시안이에요(1024×1024, 투명도 없음 — 규격 맞음). 아이콘을 또 바꾸면 `AppIcon.png`, `BrandMark`, `site/icon-192.png` · `site/apple-touch-icon.png`를 함께 바꿔요.
