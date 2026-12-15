# Forui Widget Showcase 실행 가이드 (Android Studio & 에뮬레이터)

이 프로젝트는 포크된 `forui` 라이브러리의 **순수 원본 위젯들을 일체의 스타일 오버라이딩이나 커스텀 래퍼 없이 하나씩 확인**하기 위한 전용 쇼케이스 앱입니다.

---

## 1. 폴더 구조

```text
flutter-ui/
├── pubspec.yaml                       # Dart/Flutter Workspace 루트 설정
├── forui\                             # 포크된 코어 UI 라이브러리 소스 (수정 시 쇼케이스에 즉시 반영)
│   └── lib\src\widgets\               # 베이스 위젯 구현체
└── ui_showcase\                       # 순수 위젯 쇼케이스 앱 (오버라이딩 없음)
    ├── lib\
    │   ├── main.dart                  # 카테고리별 위젯 목록 & 1개씩 순차 조회(Previous/Next) 화면
    │   └── catalog\
    │       └── widget_catalog_page.dart # 순수 Forui 전체 위젯(43개 항목) 데모 정의
    └── RUN_GUIDE.md                   # 실행 가이드 문서
```

---

## 2. Android Studio 에뮬레이터 실행 방법

1. **Android Studio**를 실행하고 저장소 내 **`ui_showcase/`** 폴더를 **Open**합니다.
   *(라이브러리 원본 코드(`forui/lib/src/...`)를 함께 편집하려면 루트 폴더인 `flutter-ui/`를 열어도 됩니다.)*
2. **Device Manager**에서 Android 에뮬레이터를 부팅합니다.
3. 상단 툴바에서 `main.dart`를 선택하고 **▶ (Run)** 버튼을 클릭합니다.

### 터미널(CLI)에서 직접 실행 시
```powershell
cd ui_showcase
flutter run
```

---

## 3. 쇼케이스 화면 조작 방법

1. **카테고리별 전체 목록 화면**:
   * `Data`, `Feedback`, `Form`, `Layout`, `Navigation`, `Overlay`, `Tile` 7개 공식 카테고리로 분류된 43개 위젯 항목이 표시됩니다.
   * 상단 **`View One-by-One (1 / 43)`** 버튼을 누르거나 개별 위젯 타일을 탭하면 단일 위젯 상세 화면으로 진입합니다.
2. **단일 위젯 하나씩 보기 화면 (One-by-One)**:
   * 선택한 위젯 하나만 화면에 렌더링됩니다.
   * 하단의 **`Previous` / `Next`** 버튼으로 `1/43`부터 `43/43`까지 모든 UI를 하나씩 순서대로 넘기며 확인할 수 있습니다.
   * 우측 상단 헤더 아이콘으로 **Touch(모바일) / Desktop 플랫폼 모드** 및 **Light / Dark 모드**를 전환할 수 있습니다.
