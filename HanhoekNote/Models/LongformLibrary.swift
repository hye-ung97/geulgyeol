import Foundation

/// 저작권 만료 한국 문학(공유마당) & 퍼블릭 도메인 영어 문학 긴 글 필사 라이브러리
enum LongformLibrary {
    static func works(for language: PracticeLanguage) -> [LongformWork] {
        language == .english ? englishWorks : koreanWorks
    }

    // MARK: - Korean Public-Domain Works (공유마당 만료저작물)
    static let koreanWorks: [LongformWork] = [
        LongformWork(
            id: "lf-ko-seosi",
            title: "서시 (전문)",
            author: "윤동주",
            sourceLabel: "공유마당 만료저작물",
            sourceURL: "https://gongu.copyright.or.kr/gongu/wrt/wrt/view.do?menuNo=200019&wrtSn=9000779",
            genre: .poetry,
            language: .korean,
            estimatedMinutes: 5,
            pages: [
                LongformPage(
                    id: "seosi-1",
                    label: "1연",
                    lines: [
                        "죽는 날까지 하늘을 우러러",
                        "한 점 부끄럼이 없기를,",
                        "잎새에 이는 바람에도",
                        "나는 괴로워했다."
                    ]
                ),
                LongformPage(
                    id: "seosi-2",
                    label: "2연",
                    lines: [
                        "별을 노래하는 마음으로",
                        "모든 죽어가는 것을 사랑해야지.",
                        "그리고 나한테 주어진 길을",
                        "걸어가야겠다.",
                        "오늘 밤에도 별이 바람에 스치운다."
                    ]
                )
            ],
            isCustom: false
        ),

        LongformWork(
            id: "lf-ko-byeol",
            title: "별 헤는 밤",
            author: "윤동주",
            sourceLabel: "공유마당 만료저작물",
            sourceURL: "https://gongu.copyright.or.kr/gongu/wrt/wrt/view.do?menuNo=200019&wrtSn=9000761",
            genre: .poetry,
            language: .korean,
            estimatedMinutes: 10,
            pages: [
                LongformPage(
                    id: "byeol-1",
                    label: "1연",
                    lines: [
                        "계절이 지나가는 하늘에는",
                        "가을로 가득 차 있습니다."
                    ]
                ),
                LongformPage(
                    id: "byeol-2",
                    label: "2연",
                    lines: [
                        "나는 아무 걱정도 없이",
                        "가을 속의 별들을 다 헤일 듯합니다.",
                        "가슴 속에 하나 둘 새겨지는 별을",
                        "이제 다 못 헤는 것은",
                        "쉬이 아침이 오는 까닭이요, 내일 밤이 남은 까닭이요."
                    ]
                ),
                LongformPage(
                    id: "byeol-3",
                    label: "3연",
                    lines: [
                        "별 하나에 추억과",
                        "별 하나에 사랑과",
                        "별 하나에 쓸쓸함과",
                        "별 하나에 동경과",
                        "별 하나에 시와, 별 하나에 어머니, 어머니."
                    ]
                ),
                LongformPage(
                    id: "byeol-4",
                    label: "4연",
                    lines: [
                        "어머님, 나는 별 하나에 아름다운 말 한 마디씩 불러 봅니다.",
                        "소학교 때 책상을 같이 했던 아이들의 이름과,",
                        "벌써 아기 어머니 된 계집애들의 이름과,",
                        "가난한 이웃 사람들의 이름과,",
                        "비둘기, 강아지, 토끼, 노새, 노루, 프랑시스 잠, 라이너 마리아 릴케."
                    ]
                ),
                LongformPage(
                    id: "byeol-5",
                    label: "5연",
                    lines: [
                        "그러나 겨울이 지나고 나의 별에도 봄이 오면",
                        "무덤 위에 파란 잔디가 피어나듯이",
                        "내 이름자 묻힌 언덕 위에도",
                        "자랑처럼 풀이 무성할 거외다."
                    ]
                )
            ],
            isCustom: false
        ),

        LongformWork(
            id: "lf-ko-nakyeop",
            title: "낙엽을 태우면서",
            author: "이효석",
            sourceLabel: "공유마당 만료저작물",
            sourceURL: "https://gongu.copyright.or.kr/gongu/wrt/wrt/view.do?menuNo=200019&wrtSn=9030060",
            genre: .essay,
            language: .korean,
            estimatedMinutes: 10,
            pages: [
                LongformPage(
                    id: "nakyeop-1",
                    label: "1문단",
                    lines: [
                        "가을이 깊어지면 나는 거의 매일 같이",
                        "뜰의 낙엽을 긁어모으지 않으면 안 된다.",
                        "날마다 떨어지는 잎을 빗자루로 쓸어",
                        "한 구석에 쌓아 두었다가 불을 지른다."
                    ]
                ),
                LongformPage(
                    id: "nakyeop-2",
                    label: "2문단",
                    lines: [
                        "마른 잎이 타들어 가는 냄새는",
                        "갓 볶아 낸 커피 냄새와도 같아서,",
                        "그 향기를 맡고 서 있노라면",
                        "문득 지나간 계절의 기억이 떠오른다."
                    ]
                ),
                LongformPage(
                    id: "nakyeop-3",
                    label: "3문단",
                    lines: [
                        "한 해의 빛깔을 다 품었던 잎들이",
                        "조용히 재가 되어 땅으로 돌아가는 동안,",
                        "하얀 연기 사이로 늦가을 햇살이",
                        "뜰 안 가득 나지막이 번져 든다."
                    ]
                ),
                LongformPage(
                    id: "nakyeop-4",
                    label: "4문단",
                    lines: [
                        "가을의 끝자락에서 불빛을 바라보며",
                        "소란하던 마음을 잠시 내려놓는다.",
                        "낙엽 타는 냄새 속에 계절은 깊어 가고",
                        "고요한 저녁이 천천히 찾아온다."
                    ]
                )
            ],
            isCustom: false
        ),

        LongformWork(
            id: "lf-ko-memil",
            title: "메밀꽃 필 무렵",
            author: "이효석",
            sourceLabel: "밤길 장면 발췌 · 만료저작물",
            sourceURL: "https://gongu.copyright.or.kr/gongu/wrt/wrt/view.do?menuNo=200019&wrtSn=9001211",
            genre: .fiction,
            language: .korean,
            estimatedMinutes: 10,
            pages: [
                LongformPage(
                    id: "memil-1",
                    label: "1문단",
                    lines: [
                        "밤중을 지난 무렵인지 죽은 듯이 고요한 속에서",
                        "짐승 같은 달의 숨소리가 손에 잡힐 듯이 들리며,",
                        "콩 포기와 옥수수 잎새가 한층 달에 푸르게 젖었다."
                    ]
                ),
                LongformPage(
                    id: "memil-2",
                    label: "2문단",
                    lines: [
                        "산허리는 온통 메밀 밭이어서 피기 시작한 꽃이",
                        "소금을 뿌린 듯이 흐붓한 달빛에 숨이 막힐 지경이다.",
                        "붉은 대궁이 향기같이 애잔하고 나귀들의 걸음도 시원하다."
                    ]
                ),
                LongformPage(
                    id: "memil-3",
                    label: "3문단",
                    lines: [
                        "길이 좁은 까닭에 세 사람은 나귀를 타고 외줄로 늘어섰다.",
                        "방울 소리가 시원스럽게 딸랑딸랑 메밀 밭께로 흘러간다."
                    ]
                ),
                LongformPage(
                    id: "memil-4",
                    label: "4문단",
                    lines: [
                        "달빛 아래 끝없이 펼쳐진 하얀 메밀 꽃밭을 지나며,",
                        "오래 품어 온 옛 이야기가 밤바람에 실려 조용히 이어진다."
                    ]
                )
            ],
            isCustom: false
        ),

        LongformWork(
            id: "lf-ko-jahwasang",
            title: "자화상",
            author: "윤동주",
            sourceLabel: "공유마당 만료저작물",
            sourceURL: "https://gongu.copyright.or.kr/gongu/wrt/wrt/view.do?menuNo=200019&wrtSn=9000799",
            genre: .poetry,
            language: .korean,
            estimatedMinutes: 7,
            pages: [
                LongformPage(
                    id: "jahwa-1",
                    label: "1페이지",
                    lines: [
                        "산모퉁이를 돌아 논가 외딴 우물을",
                        "홀로 찾아가선 가만히 들여다봅니다.",
                        "우물 속에는 달이 밝고 구름이 흐르고",
                        "하늘이 펼치고 파아란 바람이 불고 가을이 있습니다."
                    ]
                ),
                LongformPage(
                    id: "jahwa-2",
                    label: "2페이지",
                    lines: [
                        "그리고 한 사나이가 있습니다.",
                        "어쩐지 그 사나이가 미워져 돌아갑니다.",
                        "돌아가다 생각하니 그 사나이가 가엾어집니다.",
                        "도로 가 들여다보니 사나이는 그대로 있습니다."
                    ]
                ),
                LongformPage(
                    id: "jahwa-3",
                    label: "3페이지",
                    lines: [
                        "다시 그 사나이가 미워져 돌아갑니다.",
                        "돌아가다 생각하니 그 사나이가 그리워집니다.",
                        "우물 속에는 달이 밝고 구름이 흐르고",
                        "하늘이 펼치고 파아란 바람이 불고",
                        "가을이 있고 추억처럼 사나이가 있습니다."
                    ]
                )
            ],
            isCustom: false
        ),

        LongformWork(
            id: "lf-ko-dongbaek",
            title: "동백꽃",
            author: "김유정",
            sourceLabel: "도입부 발췌 · 만료저작물",
            sourceURL: "https://gongu.copyright.or.kr/gongu/wrt/wrt/view.do?menuNo=200019&wrtSn=9000397",
            genre: .fiction,
            language: .korean,
            estimatedMinutes: 8,
            pages: [
                LongformPage(
                    id: "dongbaek-1",
                    label: "1문단",
                    lines: [
                        "오늘도 또 우리 수탉이 막 쫓기었다.",
                        "내가 점심을 먹고 나무를 하러 갈 양으로 나올 때이었다.",
                        "산으로 올라서려니까 등 뒤에서 푸드덕푸드덕 하고 닭의 횃소리가 야단이다."
                    ]
                ),
                LongformPage(
                    id: "dongbaek-2",
                    label: "2문단",
                    lines: [
                        "깜짝 놀라서 고개를 돌려 보니 아니나 다르랴,",
                        "두 놈이 또 얼리었다. 점순네 수탉은 덩저리가 작고",
                        "우리 수탉은 덩저리가 크건만 늘 당하기만 한다."
                    ]
                ),
                LongformPage(
                    id: "dongbaek-3",
                    label: "3문단",
                    lines: [
                        "알싸한 그리고 향긋한 노란 동백꽃 냄새가",
                        "봄볕 가득한 산비탈에 은은하게 퍼져 나갔다."
                    ]
                )
            ],
            isCustom: false
        )
    ]

    // MARK: - English Public-Domain Works
    static let englishWorks: [LongformWork] = [
        LongformWork(
            id: "lf-en-sonnet18",
            title: "Sonnet 18",
            author: "William Shakespeare (1609)",
            sourceLabel: "Public Domain Poem",
            sourceURL: "https://www.gutenberg.org/ebooks/1041",
            genre: .poetry,
            language: .english,
            estimatedMinutes: 7,
            pages: [
                LongformPage(
                    id: "sonnet18-1",
                    label: "Quatrain 1",
                    lines: [
                        "Shall I compare thee to a summer's day?",
                        "Thou art more lovely and more temperate:",
                        "Rough winds do shake the darling buds of May,",
                        "And summer's lease hath all too short a date;"
                    ]
                ),
                LongformPage(
                    id: "sonnet18-2",
                    label: "Quatrain 2",
                    lines: [
                        "Sometime too hot the eye of heaven shines,",
                        "And often is his gold complexion dimm'd;",
                        "And every fair from fair sometime declines,",
                        "By chance or nature's changing course untrimm'd;"
                    ]
                ),
                LongformPage(
                    id: "sonnet18-3",
                    label: "Quatrain 3",
                    lines: [
                        "But thy eternal summer shall not fade,",
                        "Nor lose possession of that fair thou ow'st;",
                        "Nor shall Death brag thou wander'st in his shade,",
                        "When in eternal lines to time thou grow'st:"
                    ]
                ),
                LongformPage(
                    id: "sonnet18-4",
                    label: "Couplet",
                    lines: [
                        "So long as men can breathe or eyes can see,",
                        "So long lives this, and this gives life to thee."
                    ]
                )
            ],
            isCustom: false
        ),

        LongformWork(
            id: "lf-en-daffodils",
            title: "I Wandered Lonely as a Cloud",
            author: "William Wordsworth (1807)",
            sourceLabel: "Public Domain Poem",
            sourceURL: nil,
            genre: .poetry,
            language: .english,
            estimatedMinutes: 8,
            pages: [
                LongformPage(
                    id: "daff-1",
                    label: "Stanza 1",
                    lines: [
                        "I wandered lonely as a cloud",
                        "That floats on high o'er vales and hills,",
                        "When all at once I saw a crowd,",
                        "A host, of golden daffodils;"
                    ]
                ),
                LongformPage(
                    id: "daff-2",
                    label: "Stanza 2",
                    lines: [
                        "Beside the lake, beneath the trees,",
                        "Fluttering and dancing in the breeze.",
                        "Continuous as the stars that shine",
                        "And twinkle on the milky way."
                    ]
                ),
                LongformPage(
                    id: "daff-3",
                    label: "Stanza 3",
                    lines: [
                        "For oft, when on my couch I lie",
                        "In vacant or in pensive mood,",
                        "They flash upon that inward eye",
                        "Which is the bliss of solitude."
                    ]
                )
            ],
            isCustom: false
        ),

        LongformWork(
            id: "lf-en-walden",
            title: "Walden (Excerpt)",
            author: "Henry David Thoreau (1854)",
            sourceLabel: "Public Domain Essay",
            sourceURL: nil,
            genre: .essay,
            language: .english,
            estimatedMinutes: 8,
            pages: [
                LongformPage(
                    id: "walden-1",
                    label: "Part 1",
                    lines: [
                        "I went to the woods because I wished to live deliberately,",
                        "to front only the essential facts of life,",
                        "and see if I could not learn what it had to teach."
                    ]
                ),
                LongformPage(
                    id: "walden-2",
                    label: "Part 2",
                    lines: [
                        "Morning is when I am awake and there is a dawn in me.",
                        "To be awake is to be alive.",
                        "We must learn to reawaken and keep ourselves awake."
                    ]
                ),
                LongformPage(
                    id: "walden-3",
                    label: "Part 3",
                    lines: [
                        "Simplicity, simplicity, simplicity!",
                        "Let your affairs be as two or three, and not a hundred.",
                        "Live each day quietly, with steady hands and a clear mind."
                    ]
                )
            ],
            isCustom: false
        )
    ]
}
