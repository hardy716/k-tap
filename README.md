# K-Tap · 한국 여행 회화 앱

한국을 방문한 외국인 여행자를 위한 오프라인 우선 한국어 회화 앱. 큐레이션된 프레이즈에 iOS 텍스트-음성 변환, 현지인에게 그대로 보여줄 수 있는 풀스크린 "Show Big" 모드, 사용자 커스텀 프레이즈까지 지원합니다.

<p align="center">
  <img src="ktap-hand.svg" width="120" alt="K-Tap 로고">
</p>

## 주요 기능

- **66개 큐레이션 한국어 여행 회화** — 10개 실용 카테고리 (인사말, 길찾기, 주문, 응급 등)
- **iOS 내장 TTS** — 모든 프레이즈·예문 즉시 발음 재생
- **Show Big 모드** — 큰 한글 텍스트를 풀스크린으로 표시해 현지인이 바로 읽을 수 있음. 발음 부담 제거
- **커스텀 프레이즈** — 카메라·라이브러리 사진을 아이콘으로 첨부
- **즐겨찾기·카테고리 필터·이미지/텍스트 모드 전환**
- **완전 오프라인** — 광고와 IAP 외엔 네트워크 필요 없음
- **11개 언어** UI 지원 (인앱 언어 선택기 포함)
- **K-Tap Unlimited** ($1.99 일회성 IAP) — 커스텀 무제한 + 광고 제거

## 아키텍처

MVVM (SwiftUI + Combine `@Published`) + Protocol-Oriented DI + SPM 모듈화 + xcconfig 시크릿 인젝션.

```
┌────────────────────────────────────────────────────────────────┐
│  App 타깃 (KTap.app)                                            │
│                                                                │
│  KTapApp — 서비스 조합 및 뷰모델 주입                             │
│      │                                                         │
│  PhraseViewModel — @MainActor 코디네이터/파사드                   │
│      ├─ items (repository에서 로드)                              │
│      ├─ favoriteIDs, customPhrases (@Published 미러 상태)         │
│      └─ toggleFavorite / addCustom / speakKorean / ...          │
│                                                                │
│  Views (SwiftUI)                                               │
│      ├─ MainTabView → HomeView / FavoritesView / MyPhrasesView │
│      ├─ DetailView + ShowBigView (fullScreenCover)              │
│      ├─ PaywallView, AddPhraseView                              │
│      └─ Components: GridCard, PhraseIcon, CameraPicker,         │
│                     AdBanner, SafariView, LanguageSelector,     │
│                     ModeToggleButton                            │
│                                                                │
│  App-only Services (iOS 시스템 의존)                             │
│      ├─ StoreManager (StoreKit 2)                               │
│      ├─ SpeechService (AVFoundation TTS)                        │
│      └─ LanguageStore (인앱 로케일 오버라이드)                    │
│                                                                │
│  imports  ↓                                                    │
├────────────────────────────────────────────────────────────────┤
│  KTapDomain — 로컬 SPM 패키지 (Packages/KTapDomain)              │
│                                                                │
│  Models: PhraseItem · ExampleSentence  (public Codable structs) │
│                                                                │
│  Protocols: PhrasesRepositoryProtocol · FavoritesServiceProtocol│
│             CustomPhrasesServiceProtocol · SpeechServiceProtocol│
│             StoreProtocol · KeyValueStore                       │
│                                                                │
│  Services:  PhrasesRepository (phrases.json 로드)                │
│             FavoritesService · CustomPhrasesService             │
│             ImageStore · InMemoryKeyValueStore (테스트용)        │
│                                                                │
│  Resources: phrases.json (66 items)                            │
│                                                                │
│  Tests:     26 유닛 테스트 (서비스, 모델 라운드트립,               │
│             영속성, 마이그레이션 커버)                            │
└────────────────────────────────────────────────────────────────┘
```

### 상태 소유권 (Single Source of Truth)

| 상태 | 소유자 | 저장 위치 |
|---|---|---|
| Built-in 66 프레이즈 | `PhrasesRepository` | `phrases.json` (패키지 번들) |
| 커스텀 프레이즈 | `CustomPhrasesService` | `UserDefaults` (JSON 인코딩) |
| 커스텀 이미지 | `ImageStore` (파일시스템) | `~/Documents/CustomImages/*.jpg` |
| 즐겨찾기 ID | `FavoritesService` | `UserDefaults` (문자열 배열) |
| 구매 상태 | `StoreManager` | Apple `Transaction.currentEntitlements` |
| 언어 오버라이드 | `LanguageStore` | `UserDefaults` (선택 언어 코드) |
| UI 모드 토글 | `PhraseViewModel.isImageMode` | 세션 로컬 |

### 의존성 주입

구체 서비스들은 `KTapApp.init()`에서 한 번만 조합됩니다. `PhraseViewModel`은 initializer로 서비스를 받고 프로토콜만 안다 — 덕분에 `InMemoryKeyValueStore`와 가벼운 목으로 완전히 격리된 유닛 테스트가 가능합니다.

## 기술 스택

- **UI**: SwiftUI (iOS 17+)
- **동시성**: async/await, `@MainActor`
- **영속성**: `UserDefaults` + `ImageStore` 를 통한 파일시스템
- **TTS**: `AVSpeechSynthesizer` (한국어 음성)
- **IAP**: StoreKit 2 (`Product`, `Transaction`, `AppStore.sync`)
- **광고**: Google Mobile Ads SDK 11.x (Adaptive Banner)
- **웹뷰**: `SFSafariViewController` — 인앱 개인정보 처리방침
- **로컬라이제이션**: iOS 17+ String Catalog (`.xcstrings`)
- **테스팅**: SPM 패키지 내 XCTest
- **정적 분석**: SwiftLint (빌드 페이즈 + CI)
- **CI**: GitHub Actions (macos-15 러너)

## 지원 언어 (UI)

11개 언어. iOS 시스템 언어를 자동 상속하며, 앱 내에서도 오버라이드 가능 (툴바 🌐 버튼).

| 코드 | 이름 |
|---|---|
| en | English |
| ko | 한국어 |
| ja | 日本語 |
| zh-Hans | 简体中文 |
| zh-Hant | 繁體中文 |
| es | Español |
| de | Deutsch |
| fr | Français |
| vi | Tiếng Việt |
| pt-BR | Português (Brasil) |
| pt-PT | Português (Portugal) |

> 번역은 머신 품질입니다. 프로덕션 배포 전 원어민 리뷰 권장.

## 프로젝트 구조

```
K-Tap/
├── KTap/                          # 앱 타깃
│   ├── KTapApp.swift              # @main + 서비스 조합
│   ├── Info.plist                 # xcconfig 변수 참조
│   ├── PrivacyInfo.xcprivacy
│   ├── Localizable.xcstrings      # 11개 언어
│   ├── ViewModels/
│   │   ├── PhraseViewModel.swift
│   │   └── PhraseViewModel+Preview.swift  (#if DEBUG)
│   ├── Services/
│   │   ├── StoreManager.swift     # StoreProtocol 채택
│   │   ├── SpeechService.swift    # SpeechServiceProtocol 채택
│   │   └── LanguageStore.swift    # 로케일 상태 관리
│   ├── Views/
│   │   ├── MainTabView.swift
│   │   ├── HomeView.swift
│   │   ├── FavoritesView.swift
│   │   ├── MyPhrasesView.swift
│   │   ├── DetailView.swift       # + ShowBigView
│   │   ├── AddPhraseView.swift
│   │   ├── PaywallView.swift
│   │   └── Components/            # GridCard, PhraseIcon, CameraPicker,
│   │                              # AdBanner, SafariView, LanguageSelector
│   └── Assets.xcassets/           # AppIcon, AccentColor
├── Packages/KTapDomain/           # 로컬 Swift Package (순수 도메인)
│   ├── Package.swift
│   ├── Sources/KTapDomain/
│   │   ├── Models/                # PhraseItem, ExampleSentence
│   │   ├── Protocols/             # 5개 서비스 프로토콜 + KeyValueStore
│   │   ├── Services/              # 구체 구현 + ImageStore
│   │   └── Resources/phrases.json # 66개 프레이즈
│   └── Tests/KTapDomainTests/     # 26개 유닛 테스트
├── Config/                        # 빌드 설정
│   ├── App.xcconfig               # 기본값 (Google 테스트 ID)
│   └── Secrets.example.xcconfig   # 시크릿 파일 템플릿
├── KTap.storekit                  # 로컬 IAP 테스트 config
├── KTap.xcodeproj/
├── .swiftlint.yml                 # 200+ 규칙
├── .github/workflows/ci.yml       # macOS 러너: 빌드 + 테스트 + lint
├── privacy-policy.html            # 배포된 개인정보 처리방침 소스
└── public/                        # Firebase Hosting 배포 폴더
```

## 로컬 실행

### 요구사항

- macOS 15+, Xcode 16+
- iOS 17+ 시뮬레이터 (iPhone 15/16 권장)

### 절차

```bash
git clone https://github.com/hardy716/k-tap.git
cd k-tap
open KTap.xcodeproj
```

Xcode에서:
1. **KTap** 스킴 선택
2. iOS 17+ 시뮬레이터 선택
3. `⌘R` 실행

스킴에 `KTap.storekit` 로컬 IAP 설정이 걸려있어서 App Store Connect 계정 없이도 시뮬레이터에서 결제 흐름 테스트 가능합니다.

### 테스트 실행

```bash
xcodebuild test \
  -project KTap.xcodeproj \
  -scheme KTap \
  -sdk iphonesimulator \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -only-testing:KTapDomainTests
```

예상: **26 tests, 0 failures**.

### SwiftLint 로컬 실행

```bash
brew install swiftlint  # 한 번만
swiftlint lint
```

Xcode 빌드에도 SwiftLint 페이즈가 걸려있어서 자동 실행됩니다.

## 설정

### AdMob (프로덕션 시크릿 분리)

기본값으로 Google 공개 **테스트 ID**가 커밋되어 있어 clone 즉시 안전하게 실행됩니다. 실제 프로덕션 ID를 넣으려면:

1. `Config/Secrets.example.xcconfig`를 `Config/Secrets.xcconfig`로 복사
2. 실제 AdMob App ID / Ad Unit ID로 값 교체
3. `Config/Secrets.xcconfig`는 `.gitignore`에 등록되어 있어 커밋되지 않음

`App.xcconfig`가 `#include? "Secrets.xcconfig"` 로 optional include 하므로 파일이 있으면 override, 없으면 테스트 ID 그대로 사용합니다.

### StoreKit

`com.ktap.unlimited`는 non-consumable 일회성 IAP. 로컬 테스트는 `KTap.storekit`으로 처리. 실기기에서 sandbox 테스트를 하려면 App Store Connect에 상품 등록 + 시뮬레이터/기기에 Sandbox 테스터 계정 로그인 필요.

### Firebase Hosting (개인정보 처리방침)

`public/`가 Firebase Hosting 배포 대상. `firebase.json`과 `.firebaserc`는 `k-tap-privacy` 프로젝트 기준으로 설정됨. 재배포:

```bash
firebase deploy --only hosting
```

## CI

GitHub Actions가 매 push와 PR마다 실행:
- SwiftLint (`--strict` 모드)
- KTapDomainTests 26개 테스트 (iOS 시뮬레이터)
- Debug 빌드 (`generic/platform=iOS Simulator`)

자세히: [`.github/workflows/ci.yml`](.github/workflows/ci.yml)

## 규모

```
2.7K LOC · 3 모듈 · 8 화면 · 3 SPM 패키지 · 11 언어 · 26 테스트
```

## 라이선스

개인 프로젝트. 오픈소스 아님. 소스는 포트폴리오 리뷰 목적으로만 공개.
