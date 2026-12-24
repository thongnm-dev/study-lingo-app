import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../app/main_shell.dart';
import '../../core/session/current_user.dart';
import '../../core/widgets/brand_theme.dart';
import '../../core/widgets/not_found_page.dart';
import '../../features/account/presentation/bloc/account_cubit.dart';
import '../../features/account/presentation/pages/choose_language_page.dart';
import '../../features/account/presentation/pages/goal_page.dart';
import '../../features/account/presentation/pages/security_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/welcome_page.dart';
import '../../features/catalog/domain/entities/learning_language.dart';
import '../../features/catalog/domain/entities/learning_skill.dart';
import '../../features/center/presentation/center_menu.dart';
import '../../features/center/presentation/center_shell.dart';
import '../../features/center/presentation/pages/center_home_page.dart';
import '../../features/center/presentation/pages/section_page.dart';
import '../../features/chinese/center/chinese_center.dart';
import '../../features/chinese/writing/presentation/pages/chinese_tracing_page.dart';
import '../../features/english/center/english_center.dart';
import '../../features/english/lessons/domain/entities/english_topic.dart';
import '../../features/english/lessons/presentation/pages/english_lessons_page.dart';
import '../../features/english/lessons/presentation/pages/english_topics_page.dart';
import '../../features/home/presentation/pages/overview_page.dart';
import '../../features/home/presentation/pages/practice_page.dart';
import '../../features/learning_path/presentation/bloc/learning_path_cubit.dart';
import '../../features/learning_path/presentation/pages/learning_path_page.dart';
import '../../features/japanese/center/japanese_center.dart';
import '../../features/japanese/lessons/domain/entities/japanese_topic.dart';
import '../../features/japanese/lessons/presentation/pages/japanese_lessons_page.dart';
import '../../features/japanese/lessons/presentation/pages/japanese_topics_page.dart';
import '../../features/japanese/writing/domain/entities/japanese_script.dart';
import '../../features/japanese/writing/domain/entities/kanji.dart';
import '../../features/japanese/writing/domain/entities/writing_character.dart';
import '../../features/japanese/writing/presentation/pages/character_tracing_page.dart';
import '../../features/japanese/writing/presentation/pages/kanji_detail_page.dart';
import '../../features/japanese/writing/presentation/pages/kanji_list_page.dart';
import '../../features/japanese/writing/presentation/pages/writing_home_page.dart';
import '../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/quiz/domain/entities/quiz_question.dart';
import '../../features/quiz/presentation/bloc/quiz_bloc.dart';
import '../../features/quiz/presentation/pages/quiz_page.dart';
import '../../features/rewards/presentation/pages/rewards_page.dart';
import '../../features/reminders/presentation/pages/reminders_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/settings/presentation/pages/legal_page.dart';
import '../../features/study/domain/entities/study_topic.dart';
import '../../features/study/presentation/pages/study_lessons_page.dart';
import '../di/service_locator.dart';
import 'route_names.dart';

/// Type-safe payload for the CharacterTracingPage route's `extra`. Either
/// [script] or [characters] must be non-null (the page asserts that).
class CharacterTracingArgs {
  const CharacterTracingArgs({this.script, this.characters, this.title});
  final JapaneseScript? script;
  final List<WritingCharacter>? characters;
  final String? title;
}

/// Type-safe payload for the EnglishTopicsPage route.
class EnglishTopicsPageArgs {
  const EnglishTopicsPageArgs({required this.skill});
  final LearningSkill skill;
}

/// Type-safe payload for the EnglishLessonsPage route.
class EnglishLessonsPageArgs {
  const EnglishLessonsPageArgs({required this.topic});
  final EnglishTopic topic;
}

/// Type-safe payload for the JapaneseTopicsPage route.
class JapaneseTopicsPageArgs {
  const JapaneseTopicsPageArgs({required this.skill});
  final LearningSkill skill;
}

/// Type-safe payload for the JapaneseLessonsPage route.
class JapaneseLessonsPageArgs {
  const JapaneseLessonsPageArgs({required this.topic});
  final JapaneseTopic topic;
}

/// Type-safe payload for the StudyLessonsPage route (themed Study tab).
class StudyLessonsPageArgs {
  const StudyLessonsPageArgs({required this.topic});
  final StudyTopic topic;
}

/// Type-safe payload for the LearningPathPage route.
class LearningPathPageArgs {
  const LearningPathPageArgs({required this.language});
  final LearningLanguage language;
}

/// Type-safe payload for the QuizPage route. The questions are wired into the
/// scoped QuizBloc; the title is shown in the app bar.
class QuizPageArgs {
  const QuizPageArgs({
    required this.questions,
    required this.lessonTitle,
    this.languageCode,
  });
  final List<QuizQuestion> questions;
  final String lessonTitle;

  /// Colors the quiz for its language.
  final String? languageCode;
}

/// A page's payload is lost when its address is opened directly or the browser
/// reloads it. Leads to [fallback] then, where the user can pick again.
GoRouterRedirect _needs<T>(String fallback) =>
    (_, state) => state.extra is T ? null : fallback;

/// Leads to the language choice when the user doesn't study [lang].
GoRouterRedirect _studies(String lang) => (_, _) {
  final state = getIt<AccountCubit>().state;
  if (state.account == null) return RouteNames.overview;
  return state.studies(lang) ? null : '${RouteNames.chooseLanguage}?lang=$lang';
};

/// Lessons, practice and review cover the whole screen, without the navigation
/// of the center.
List<GoRoute> _exercises(CenterMenu menu) => [
  for (final (route, page) in <(String, GoRouterWidgetBuilder)>[
    (menu.lessonRoute, (_, state) => menu.lesson(state.pathParameters)),
    (
      'grammar/:id/practice',
      (_, state) => menu.practice(state.pathParameters['id']!),
    ),
    ('review', (context, _) => menu.review(context)),
  ])
    GoRoute(
      path: '${menu.path}/$route',
      redirect: _studies(menu.lang),
      builder: (context, state) => BrandTheme(
        key: ValueKey(state.uri.path),
        languageCode: menu.lang,
        child: page(context, state),
      ),
    ),
];

/// Navigation of one language center. It opens only for a language the user
/// studies; any other leads to the language choice.
ShellRoute _center(CenterMenu menu) => ShellRoute(
  builder: (_, state, child) => CenterShell(
    key: ValueKey(menu.lang),
    menu: menu,
    location: state.uri.path,
    child: child,
  ),
  routes: [
    GoRoute(
      path: menu.path,
      redirect: _studies(menu.lang),
      pageBuilder: (_, state) => NoTransitionPage(
        key: state.pageKey,
        child: CenterHomePage(menu: menu),
      ),
      routes: [
        for (final section in menu.sections)
          GoRoute(
            path: section.slug,
            pageBuilder: (_, state) => NoTransitionPage(
              key: state.pageKey,
              child: SectionPage(menu: menu, section: section),
            ),
            routes: [
              if (section.detail case final detail?)
                GoRoute(
                  path: ':id',
                  pageBuilder: (_, state) => NoTransitionPage(
                    key: state.pageKey,
                    child: SectionDetailPage(
                      menu: menu,
                      child: detail(state.pathParameters['id']!),
                    ),
                  ),
                ),
            ],
          ),
      ],
    ),
  ],
);

/// App-wide router. Auth gate via `redirect`: every route except the welcome
/// and sign-in pages requires a signed-in user; otherwise the user is sent to
/// the welcome page.
final GoRouter appRouter = GoRouter(
  initialLocation: RouteNames.overview,
  redirect: (context, state) {
    final isSignedIn = getIt<CurrentUser>().value != null;
    final goingToAuth =
        state.matchedLocation == RouteNames.welcome ||
        state.matchedLocation == RouteNames.auth ||
        state.matchedLocation == RouteNames.register ||
        state.matchedLocation == RouteNames.forgotPassword;
    final isOpen =
        goingToAuth ||
        state.matchedLocation == RouteNames.terms ||
        state.matchedLocation == RouteNames.privacy;
    if (!isSignedIn && !isOpen) return RouteNames.welcome;
    return null;
  },
  errorBuilder: (_, _) => const NotFoundPage(),
  routes: [
    GoRoute(path: RouteNames.welcome, builder: (_, _) => const WelcomePage()),
    GoRoute(path: RouteNames.auth, builder: (_, _) => const LoginPage()),
    GoRoute(path: RouteNames.register, builder: (_, _) => const RegisterPage()),
    GoRoute(
      path: RouteNames.forgotPassword,
      builder: (_, _) => const ForgotPasswordPage(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          MainShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RouteNames.overview,
              builder: (_, _) => const OverviewPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RouteNames.rewards,
              builder: (_, _) => const RewardsPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RouteNames.profile,
              builder: (_, _) => const ProfilePage(),
            ),
          ],
        ),
      ],
    ),
    for (final menu in [englishCenter, japaneseCenter, chineseCenter]) ...[
      ..._exercises(menu),
      _center(menu),
    ],
    GoRoute(
      path: RouteNames.chooseLanguage,
      builder: (_, state) =>
          ChooseLanguagePage(initial: state.uri.queryParameters['lang']),
    ),
    GoRoute(
      path: RouteNames.goal(':lang'),
      builder: (_, state) {
        final lang = state.pathParameters['lang']!;
        return BrandTheme(
          languageCode: lang,
          child: GoalPage(lang: lang),
        );
      },
    ),
    GoRoute(path: RouteNames.security, builder: (_, _) => const SecurityPage()),
    GoRoute(
      path: RouteNames.englishTopics,
      redirect: _needs<EnglishTopicsPageArgs>(RouteNames.overview),
      builder: (_, state) {
        final args = state.extra! as EnglishTopicsPageArgs;
        return BrandTheme(
          languageCode: 'en',
          child: EnglishTopicsPage(skill: args.skill),
        );
      },
    ),
    GoRoute(
      path: RouteNames.englishLessons,
      redirect: _needs<EnglishLessonsPageArgs>(RouteNames.overview),
      builder: (_, state) {
        final args = state.extra! as EnglishLessonsPageArgs;
        return BrandTheme(
          languageCode: 'en',
          child: EnglishLessonsPage(topic: args.topic),
        );
      },
    ),
    GoRoute(
      path: RouteNames.japaneseTopics,
      redirect: _needs<JapaneseTopicsPageArgs>(RouteNames.overview),
      builder: (_, state) {
        final args = state.extra! as JapaneseTopicsPageArgs;
        return BrandTheme(
          languageCode: 'ja',
          child: JapaneseTopicsPage(skill: args.skill),
        );
      },
    ),
    GoRoute(
      path: RouteNames.japaneseLessons,
      redirect: _needs<JapaneseLessonsPageArgs>(RouteNames.overview),
      builder: (_, state) {
        final args = state.extra! as JapaneseLessonsPageArgs;
        return BrandTheme(
          languageCode: 'ja',
          child: JapaneseLessonsPage(topic: args.topic),
        );
      },
    ),
    GoRoute(
      path: RouteNames.studyLessons,
      redirect: _needs<StudyLessonsPageArgs>(RouteNames.overview),
      builder: (_, state) {
        final args = state.extra! as StudyLessonsPageArgs;
        return BrandTheme(
          languageCode: args.topic.languageCode,
          child: StudyLessonsPage(topic: args.topic),
        );
      },
    ),
    GoRoute(
      path: RouteNames.learningPath,
      redirect: _needs<LearningPathPageArgs>(RouteNames.overview),
      builder: (_, state) {
        final args = state.extra! as LearningPathPageArgs;
        return BlocProvider(
          create: (_) => getIt<LearningPathCubit>(),
          child: BrandTheme(
            languageCode: args.language.code,
            child: LearningPathPage(language: args.language),
          ),
        );
      },
    ),
    GoRoute(
      path: RouteNames.quiz,
      redirect: _needs<QuizPageArgs>(RouteNames.overview),
      builder: (_, state) {
        final args = state.extra! as QuizPageArgs;
        return BlocProvider(
          create: (_) => getIt<QuizBloc>(param1: args.questions),
          child: BrandTheme(
            languageCode: args.languageCode,
            child: QuizPage(lessonTitle: args.lessonTitle),
          ),
        );
      },
    ),
    GoRoute(path: RouteNames.practice, builder: (_, _) => const PracticePage()),
    GoRoute(
      path: RouteNames.editProfile,
      builder: (_, _) => const EditProfilePage(),
    ),
    GoRoute(path: RouteNames.settings, builder: (_, _) => const SettingsPage()),
    GoRoute(path: RouteNames.terms, builder: (_, _) => const TermsPage()),
    GoRoute(path: RouteNames.privacy, builder: (_, _) => const PrivacyPage()),
    GoRoute(
      path: RouteNames.reminders,
      builder: (_, _) => const RemindersPage(),
    ),
    GoRoute(
      path: RouteNames.japaneseWritingHome,
      builder: (_, _) =>
          const BrandTheme(languageCode: 'ja', child: WritingHomePage()),
    ),
    GoRoute(
      path: RouteNames.japaneseTracing,
      redirect: _needs<CharacterTracingArgs>(
        RouteNames.centerSection('ja', 'writing'),
      ),
      builder: (_, state) {
        final args = state.extra! as CharacterTracingArgs;
        return BrandTheme(
          languageCode: 'ja',
          child: CharacterTracingPage(
            script: args.script,
            characters: args.characters,
            title: args.title,
          ),
        );
      },
    ),
    GoRoute(
      path: RouteNames.japaneseKanjiList,
      builder: (_, _) =>
          const BrandTheme(languageCode: 'ja', child: KanjiListPage()),
    ),
    GoRoute(
      path: RouteNames.japaneseKanjiDetail,
      redirect: _needs<Kanji>(RouteNames.japaneseKanjiList),
      builder: (_, state) {
        final kanji = state.extra! as Kanji;
        return BrandTheme(
          languageCode: 'ja',
          child: KanjiDetailPage(kanji: kanji),
        );
      },
    ),
    GoRoute(
      path: RouteNames.chineseTracing,
      builder: (_, _) =>
          const BrandTheme(languageCode: 'zh', child: ChineseTracingPage()),
    ),
  ],
);
