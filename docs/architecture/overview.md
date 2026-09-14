# Tổng quan kiến trúc

## Mục tiêu

Study Lingo là app học **tiếng Anh** và **tiếng Nhật** dành cho **người dùng nói tiếng Việt**. Hai ngôn ngữ học (EN/JA) là công dân hạng nhất; **tiếng Việt là ngôn ngữ mẹ đẻ** dùng để giải thích, dịch nghĩa, và prompt câu hỏi quiz. Mọi feature (vocabulary, lessons, quiz, audio, writing practice) phải thiết kế để hoạt động cho cả hai target từ đầu, kể cả những đặc thù tiếng Nhật: kanji/kana, furigana, JLPT, thứ tự nét.

> **Quy tắc mẹ đẻ:** khi người học chọn EN hoặc JA làm target, **gloss/giải thích luôn bằng tiếng Việt**, không phải "ngôn ngữ kia trong cặp song ngữ". Chi tiết tại [Đa ngôn ngữ](./localization.md).

## Monorepo

```
StudyEngApp/
├── mobile/              # Flutter app (iOS/Android/Web)
├── golang-services/     # Go backend (REST API + PostgreSQL)
└── docs/                # Shared design docs & specs
```

| Module | Path | Stack | Tech decisions |
|--------|------|-------|----------------|
| Mobile | `mobile/` | Flutter + BLoC + Material 3 | [mobile-tech-decisions.md](./mobile-tech-decisions.md) |
| Backend | `golang-services/` | Go + Echo + PostgreSQL + sqlc | [backend-tech-decisions.md](./backend-tech-decisions.md) |

## Nguyên tắc tổ chức (Mobile)

### Feature-first

Code chia theo **feature**, không phải theo lớp. Mỗi feature trong `mobile/lib/features/<name>/` là một lát hoàn chỉnh chứa `domain/` + `data/` + `presentation/`.

```
mobile/lib/
├── main.dart                  # bootstrap: observer + DI + runApp
├── app/                       # MaterialApp + MainShell
├── core/                      # cross-cutting (theme, network, exceptions, session, base UseCase)
├── config/                    # DI, BlocProviders, Router
├── shared/widgets/            # widget tái dùng giữa features
├── l10n/                      # ARB files
└── features/
    ├── auth/                  # đăng nhập / đăng ký / quên mật khẩu
    ├── home/                  # trang chủ (overview dashboard)
    ├── study/                 # study topics → lessons flow
    ├── quiz/                  # quiz engine
    ├── english/               # EN-specific (lessons, vocabulary)
    ├── japanese/              # JA-specific (lessons, vocabulary, writing)
    ├── learning_path/         # lộ trình học
    ├── chat/                  # chat
    ├── profile/               # hồ sơ + daily progress
    ├── settings/              # cài đặt + locale
    └── reminders/             # nhắc nhở học tập
```

### Hướng phụ thuộc một chiều

```mermaid
flowchart LR
    P[presentation<br/>Bloc/Cubit + Page + Widget] --> D[domain<br/>Entity + Repository interface + UseCase]
    DT[data<br/>DataSource + Repository impl] --> D
```

- `presentation` chỉ biết `domain`.
- `data` chỉ biết `domain`.
- `domain` **không** biết `presentation` và `data`.
- Đổi data layer (in-memory → REST API) không bao giờ phải động vào `presentation`.

### Bloc chỉ nói chuyện với use case

```mermaid
flowchart LR
    UI[Page / Widget] -- event --> BL[Bloc/Cubit]
    BL -- call --> UC[UseCase]
    UC -- Either&lt;Failure, T&gt; --> BL
    UC -- gọi --> RI[Repository interface]
    RI -. implements .-> RIMP[Repository impl]
    RIMP --> DS[DataSource<br/>InMemory / Dio]
```

Quy tắc bất biến: **Bloc không gọi repository trực tiếp** — luôn qua use case. Use case là nơi duy nhất chuyển exception sang `Failure`.

### Singleton có chủ đích để truyền state giữa các feature

Không có `MultiRepositoryProvider` ở app root. Khi feature A cần phản ứng với sự kiện của feature B, chia sẻ trạng thái qua một **repository singleton** trong GetIt:

- `ProgressRepository` (singleton) — `QuizBloc` ghi vào, `ProfileStatsCubit` subscribe `watch()`.
- `LanguageCubit` (singleton, app-wide) — ngôn ngữ phiên học hiện tại.
- `CurrentUser` (singleton) — giữ `AuthUser?`.

## Vòng đời ứng dụng

```mermaid
sequenceDiagram
    participant main as main.dart
    participant DI as service_locator
    participant App as StudyLingoApp
    participant Router as GoRouter
    participant Auth as AuthPage
    participant Shell as MainShell

    main->>main: Bloc.observer = AppBlocObserver()
    main->>DI: setupServiceLocator()
    main->>App: runApp(StudyLingoApp())
    App->>Router: MaterialApp.router(routerConfig: appRouter)
    Router->>Router: redirect: CurrentUser == null ?
    Router-->>Auth: /auth
    Auth->>DI: getIt<CurrentUser>().value = user
    Auth->>Router: context.go('/home/overview')
    Router->>Shell: StatefulShellRoute → tab Overview
```
