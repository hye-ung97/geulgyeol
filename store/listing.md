# App Store 등록 정보

App Store Connect에 넣은 글을 그대로 적어 둔 곳이에요(2026-12-14 입력). 스토어의 글을 고칠 때 여기도 같이 고쳐요.
스크린샷은 `store/screenshots/`에 둬요(저장소에는 올리지 않아요). 지금 스토어에는 홍보 이미지(한국어 `ipad-13-promo/`, 영어 `ipad-13-promo-en/`, 원본은 `.doan/canvases/store-promo*.html`)가 올라가 있어요. 규격: 아이패드 13형 2064×2752(세로) 또는 2752×2064(가로). PNG · JPEG, 알파 채널(투명도) 없이. iPad 전용 앱이라 iPhone 스크린샷은 필요 없어요.

| 항목 | 값 |
|---|---|
| App Store Connect 앱 | [글결: 손글씨 연습](https://appstoreconnect.apple.com/apps/6846897828/distribution) (Apple ID 6846897828) |
| 번들 ID | `app.geulgyeol.ios` |
| SKU | `geulgyeol-ios` |
| 기기 | iPad 전용 (iPadOS 17 이상) |
| 기본 언어 | 한국어 (추가: 영어(미국)) |
| 카테고리 | 교육 (보조: 라이프스타일) |
| 가격 | 무료 |
| 출시 국가 | 147개 국가 · 지역: EU 27개국(멍타임과 같음, DSA 거래자 정보 미제출)과 중국 본토(ICP 등록 · 보안 평가 · AIGC 신고 필요)를 뺐어요 |
| Mac · Vision Pro | 판매하지 않음 (Apple Silicon Mac 체크 해제) |
| 콘텐츠 권한 | 예, 타사 콘텐츠(퍼블릭 도메인 글귀 · OFL 글꼴)를 쓸 권한이 있음 |
| 출시 방식 | 승인 후 자동 출시 (멍타임과 같음) |
| 심사 연락처 | 멍타임과 같음 (Hyeyeong Sung · hysubyou@gmail.com · 전화번호) |
| 연령 등급 | 4+ (해당 항목 없음) |
| 앱이 수집하는 개인정보 | 수집하지 않음 |
| 저작권 | 2026 hye-ung (멍타임과 같은 표기) |
| 지원 URL | https://hye-ung97.github.io/geulgyeol/support.html |
| 마케팅 URL | https://hye-ung97.github.io/geulgyeol/ |
| 개인정보 처리방침 URL | https://hye-ung97.github.io/geulgyeol/privacy.html (한국어 · 영어(미국) 현지화에 각각 넣어요) |

앱 안의 ‘앱 정보’ 화면도 같은 주소를 가리켜요(`HanhoekNote/Views/AppInfoSheetView.swift`의 `AppLinks`). 주소를 바꾸면 두 곳을 같이 고쳐요.

## 한국어

- **이름** (30자): 글결: 손글씨 연습
  - ‘글결’만으로는 이미 다른 앱이 쓰고 있어서 등록되지 않았어요. 홈 화면 아이콘 아래 이름은 그대로 ‘글결’이에요(Info.plist `CFBundleDisplayName`).
- **부제** (30자): 한글 · 영문 손글씨 교정과 필사
- **프로모션 텍스트** (170자): 기초 획부터 윤동주의 「별 헤는 밤」까지. Apple Pencil로 하루 한 줄씩, 내 글씨의 결을 다듬어 보세요. 광고 없이 모두 무료예요.
- **키워드** (100자, 이름 · 부제에 있는 낱말은 빼요): `악필교정,글씨연습,펜글씨,캘리그라피,한글쓰기,받침,영어필기체,필기체,글씨체,필기연습,시필사,따라쓰기,연습장,원고지,윤동주,손편지`
  - Apple 상표(예: ‘애플펜슬’ 같은 우리말 표기 포함)는 키워드에 넣지 않아요. Apple 상표 가이드라인은 상표의 발음 · 외국어 표기도 금지해요. 설명에서는 “Apple Pencil로 …”처럼 호환을 알리는 문장으로만 써요.

**설명**

```
글결은 iPad와 Apple Pencil로 손글씨를 연습하는 노트예요.
기초 획부터 시 한 편까지, 하루 한 줄씩 내 글씨의 결을 다듬어 보세요.

이렇게 연습해요
• 기초 획 · 자모: 가로 · 세로 획과 기본 자음 모양부터 차근차근.
• 받침 균형: 글자가 기울어지지 않게 받침 자리를 잡아요.
• 속담 · 명언 · 시구: 마음에 남는 짧은 문장으로 자간과 행간을 맞춰요.
• 긴 글 필사: 윤동주 「별 헤는 밤」, 이효석 「메밀꽃 필 무렵」 같은 시와 산문을 한 편씩 따라 써요.
• 내 문장: 직접 입력한 문장이나 붙여 넣은 긴 글로도 연습해요.
• 영어 손글씨: 알파벳과 4선 가이드, 필기체까지.

이런 점이 좋아요
• Apple Pencil의 필압과 기울기를 살린 만년필 느낌의 필기.
• 원고지 칸 · 줄노트 · 빈 종이, 점점 흐려지는 따라 쓰기 가이드.
• 한글 13종 · 영문 8종 연습 글꼴. 가지고 있는 글꼴도 불러올 수 있어요.
• 손바닥 터치 무시를 켜면 손을 편하게 얹고 써요.
• 연습 기록을 나란히 놓고 글씨가 달라진 걸 비교해요.
• 무료, 광고 없음, 회원가입 없음. 개인정보를 수집하지 않고, 모든 기록은 iPad 안에만 저장돼요.

시와 산문은 저작권 보호 기간이 끝난 작품만 담았어요.
```

## English (U.S.)

- **Name**: Geulgyeol (등록됨)
- **Subtitle**: Korean & English handwriting
- **Promotional text**: From basic strokes to a whole poem. Write one calm line a day with Apple Pencil and refine your Korean and English handwriting. Free, with no ads.
- **Keywords**: `penmanship,calligraphy,cursive,hangul,practice,pencil,copywork,poetry,lettering,alphabet,tracing`

**Description**

```
Geulgyeol is a handwriting notebook for iPad and Apple Pencil. "Geulgyeol" (글결) means the grain of your handwriting.
From basic strokes to a whole poem, refine it one calm line a day.

Ways to practice
• Basics: strokes, Hangul letters, and the alphabet, one step at a time.
• Balance: place Korean final consonants so letters sit straight.
• Proverbs, quotes and poetry: short lines for even spacing and rhythm.
• Long-form copying: whole public-domain poems and prose, such as Shakespeare's Sonnet 18 and Thoreau's Walden, page by page.
• Your own text: type a sentence or paste a longer piece.
• English handwriting: four-line guides and cursive fonts.

What you get
• Fountain-pen ink that follows Apple Pencil pressure and tilt.
• Grid, lined or blank paper, with tracing guides that fade as you go.
• 13 Korean and 8 English practice fonts, or import your own.
• Palm rejection, so you can rest your hand while you write.
• Saved sheets side by side, to see how your handwriting changes.
• Free, no ads, no account. No personal data is collected; everything stays on your iPad.

The app is in Korean and English and follows your device language.
```

## 심사 메모 (App Review notes)

멍타임 1.0은 첫 제출에서 **Guideline 2.1 - Information Needed**를 받아, 실기기 화면 녹화와 아래 7가지 설명을 요청받았어요. 글결은 처음부터 이 내용을 **앱 심사 정보 → 메모**에 넣고 영상을 첨부했어요(2026-12-14).

- **메모 칸은 4,000자까지**예요. 아래 글은 3,779자예요. 고칠 때 넘지 않게 해요.
- **영상**: `geulgyeol-review-1.0-build2.mp4`(4분 35초, 1280×890 H.264, 6.8MB). iPad Air 11형(M4) · iPadOS 27.2에서 빌드 1.0 (2)로 녹화했어요. 빌드 3은 코스 설명 문구만 바뀌어서 같은 영상을 쓰고, 메모에 그렇게 적었어요. 녹화 중 기기를 돌린 구간은 똑바로 세우고 용량만 줄였어요(자른 곳 없음). 원본과 변환본은 `~/Downloads`에 있고 저장소에는 올리지 않아요.
- 영상에 실제로 나온 장면만 적었어요. ‘사진 앱에 저장’과 글꼴 가져오기는 영상에 없어서 1번 항목에는 빼고, 3번(기능 안내)에만 적었어요.
- 빌드 번호를 올려서 다시 녹화하면 1번 항목의 파일 이름 · 기기 · OS · 장면을 함께 고쳐요. 직접 테스트한 기기만 적어요.

```text
Hello App Review Team,

Here is information about Geulgyeol (글결), version 1.0 (build 3).

1. Physical-device screen recording
Video: geulgyeol-review-1.0-build2.mp4 (attached, 4 min 35 s)
Device tested and used for recording: iPad Air 11-inch (M4)
Operating system: iPadOS 27.2
The video was recorded with build 2. Build 3 only rewords three course descriptions, so the video still shows the current app.
The recording starts from the iPad Home Screen and launches the app. It shows today's prompt, writing with Apple Pencil, changing the text size and opening the font list, rotating the iPad between landscape and portrait while the handwriting stays on the sheet, saving practice notes, poetry and proverb lines from the courses, practicing a sentence typed by the user, the About screen (version, privacy policy, support), the Practice History gallery with before/after comparison, long-form copying of a Korean poem in tracing and copying modes, and English practice including Shakespeare's Sonnet 18.
Because the iPad was rotated, the rotated parts were turned upright in the video file, and the file was compressed for upload. Nothing was cut.
There is no account registration, login, account deletion, content shared with other users, or paid content, because the app has none of these features.

2. Purpose and target audience
A free handwriting practice app for iPad and Apple Pencil, for adults and students who want neater Korean (Hangul) or English handwriting: stroke and letterform drills, proverbs, quotes and poetry, long-form copying of public-domain texts, and the user's own sentences. Users write over guide paper, save sheets and compare them over time. It works offline, without ads or an account.

3. Setup and access to main features
No credentials, sample files, network connection or special hardware are required. Apple Pencil is recommended; finger input works while the Apple Pencil-only (palm rejection) setting is off.
- Home: tap "바로 연습 시작 →" (Start Practice) and write on the sheet.
- Courses: "코스 목록" (Courses), or the sidebar in landscape.
- Long-form: "긴 글 필사" (Long-Form), then choose a poem or prose piece.
- Your own text: "+ 내 문장 바로 연습" (Custom Prompt).
- Saving: "기록 저장" (Save Note), then "기록" (History) to compare notes. "사진 앱에 저장" (Save to Photos) uses add-only Photos permission.
- Fonts: "글꼴" (Fonts) to switch fonts or import a .ttf/.otf file from Files.
- About: the (i) button (portrait) or "앱 정보" (About) in the sidebar (landscape): privacy policy, support, text sources, font licenses.
The interface follows the device language (Korean or English).

4. External services, tools, and platforms
Built with SwiftUI and PencilKit. All texts, fonts and features are bundled. No remote APIs, servers, sign-in, payments, AI services, ads or analytics. Data stays on the device. GitHub Pages hosts the public support and privacy pages.

5. Regional differences
Features and content are the same in every region. The interface is localized to Korean and English based on the device language.

6. Regulated services and third-party material
No regulated services. The Korean literary texts are works whose copyright has expired (listed in the Korea Copyright Commission's public-domain collection, Gongu Madang). The English texts are public domain (Shakespeare, Wordsworth, Thoreau, Emerson, Dickinson). The Korean renderings of lines from the Analects, the Dao De Jing and Emerson's "Self-Reliance" are our own new translations from the public-domain originals. Each text shows its author and source. All 21 fonts are under the SIL Open Font License 1.1; their notices are in the About screen.

7. In-App Purchase
None. The app and all features are free, with no subscriptions, purchases or ads.

Thank you for reviewing our submission.
```
