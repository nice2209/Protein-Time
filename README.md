# 🥤 프로틴타임 (Protein Time)

> 나만의 단백질 섭취 루틴을 스마트하게 관리하는 앱

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-lightgrey)](#)

---

## 📱 플랫폼 현황

| 플랫폼 | 상태 | 비고 |
|--------|------|------|
| Android | ✅ 완료 | Galaxy S21+ 테스트 완료 |
| iOS | 🔄 진행 중 | Codemagic 빌드 설정 중 |

---

## ✨ 주요 기능

### 핵심 기능
- 🏠 **홈 대시보드** — 오늘 단백질 달성률 (원형 게이지), 다음 섭취까지 카운트다운
- 📊 **섭취 기록** — 수동 기록 / 디바이스 자동 기록, 날짜별 조회
- 🤖 **AI 추천** — OpenAI 기반 맞춤 단백질 섭취 계획 생성
- 🔔 **스마트 알림** — 섭취 시간 알림 (flutter_local_notifications)
- 📱 **BLE 디바이스 연동** — 프로틴 디스펜서 하드웨어 연동 (flutter_blue_plus)

### 인증
- 이메일/비밀번호 회원가입 (이메일 인증 포함)
- Google 소셜 로그인
- 비밀번호 재설정

### UX/UI
- 🌙 다크 / ☀️ 라이트 모드 토글 (설정에서 전환)
- 상단 슬라이드 토스트 알림 (성공 / 오류 / 경고 색상 구분)
- 저장 안하고 나가면 확인 다이얼로그
- 화면 진입 Fade-in / Slide 애니메이션
- 온보딩 도트 인디케이터
- 🥚 이스터에그 2종 숨겨져 있음

### 온보딩 (5단계)
1. 신체 정보 입력 (키, 몸무게, 근육량, 나이)
2. 섭취 목적 선택 + 하루 섭취 횟수
3. 프로틴 제품 정보 입력
4. 섭취 시간 설정
5. 설정 완료

---

## 🛠 기술 스택

| 영역 | 기술 |
|------|------|
| **프레임워크** | Flutter 3.x + Dart 3.x |
| **상태 관리** | Riverpod 2.x (코드 생성 방식) |
| **라우팅** | GoRouter |
| **백엔드** | Firebase (Auth + Firestore + Cloud Functions + FCM) |
| **AI** | OpenAI API (Cloud Functions 경유) |
| **로컬 저장** | SharedPreferences |
| **알림** | flutter_local_notifications |
| **BLE** | flutter_blue_plus |
| **모델** | Freezed + json_serializable |

---

## 🗂 프로젝트 구조

```
lib/
├── app.dart                    # 앱 진입점 (테마, 라우터)
├── main.dart
├── application/                # 상태 관리 (Riverpod Controllers)
│   ├── auth/
│   ├── home/
│   ├── intake/
│   ├── profile/
│   └── ai/
├── core/
│   ├── constants/              # 색상, 사이즈, 문자열
│   ├── providers/              # 전역 Provider (theme 등)
│   ├── services/               # 알림 서비스
│   ├── theme/                  # 라이트/다크 테마
│   └── utils/                  # 공통 유틸
├── data/
│   ├── datasources/            # Firebase 데이터 소스
│   └── repositories/           # Repository 구현체
├── domain/
│   └── models/                 # Freezed 불변 모델
├── presentation/               # UI 레이어
│   ├── auth/                   # 로그인, 회원가입, 이메일 인증
│   ├── home/                   # 홈 대시보드
│   ├── onboarding/             # 온보딩 (5단계) + AI 결과
│   ├── profile/                # 프로필, 계정 관리
│   ├── records/                # 섭취 기록 상세
│   ├── settings/               # 섭취/프로틴/알림 설정
│   ├── device/                 # BLE 디바이스 연결
│   └── common/                 # 공통 위젯
└── routing/                    # GoRouter 설정
```

---

## 🚀 시작하기

### 사전 요구사항
- Flutter 3.x 이상
- Dart 3.x 이상
- Firebase 프로젝트 설정 완료

### 설치

```bash
# 저장소 클론
git clone https://github.com/nice2209/Protein-Time.git
cd Protein-Time/protein_time

# 패키지 설치
flutter pub get

# 코드 생성 (Freezed, Riverpod)
dart run build_runner build --delete-conflicting-outputs

# 앱 실행
flutter run
```

### Firebase 설정
1. Firebase Console에서 프로젝트 생성
2. Android: `google-services.json` → `android/app/`
3. iOS: `GoogleService-Info.plist` → `ios/Runner/`
4. `lib/firebase_options.dart` 생성 (`flutterfire configure`)

---

## 📸 화면 구성 (13개)

| ID | 화면 | 설명 |
|----|------|------|
| S-001 | 스플래시 | 앱 로고 + 로딩 스피너 |
| S-002 | 로그인/회원가입 | 이메일 + Google 소셜 |
| S-003 | 초기 설정 (온보딩) | 5단계 설정 플로우 |
| S-004 | 홈 | 달성률, 카운트다운, 기록 |
| S-005 | 프로필 | 신체정보, 다크모드, 설정 |
| S-006 | 섭취 설정 | 목표 단백질, 하루 횟수 |
| S-007 | 프로틴 설정 | 제품 영양 정보 |
| S-008 | AI 추천 결과 | OpenAI 맞춤 플랜 |
| S-009 | 섭취 기록 상세 | 날짜별 기록 조회 |
| S-010 | 알림 설정 | 시간별 알림 관리 |
| S-011 | 디바이스 연결 | BLE 디스펜서 연동 |
| S-012 | 에러/알림 팝업 | 공통 다이얼로그 |
| S-013 | 계정 관리 | 탈퇴, 비밀번호 변경 |

---

## 📋 개발 현황

### v2.0.0 (현재)
- ✅ 전체 UI/UX 개선 (애니메이션, 다크모드)
- ✅ 상단 슬라이드 토스트 알림 시스템
- ✅ 저장 확인 다이얼로그 (프로필, 설정)
- ✅ Google 로그인 아이콘 개선 (4색 G 로고)
- ✅ 이스터에그 2종
- ✅ 앱 아이콘 / 스플래시 로고 이미지 적용
- ✅ 비밀번호 찾기 기능
- ✅ 온보딩 도트 인디케이터
- ✅ Firebase SMTP 이메일 인증 한국어 템플릿

### v1.0.0
- ✅ 전체 화면 구성 완료
- ✅ Firebase 인증/Firestore 연동
- ✅ 알림 시스템 (로컬 알림)
- ✅ AI 추천 (OpenAI)
- ✅ Clean Architecture 구조

### 예정
- 🔄 iOS 빌드 & 배포 (Codemagic)
- ⏳ BLE 디스펜서 하드웨어 프로토콜 연동
- ⏳ 카카오 로그인 (사업자 등록 후)
- ⏳ App Store / Play Store 출시

---

## 👨‍💻 개발자

**PT Team**

---

## 📄 라이선스

Private Project — All rights reserved.
