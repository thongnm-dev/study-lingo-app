import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../../core/constants/app_constants.dart';
import '../../core/network/dio_client.dart';
import '../../core/session/current_user.dart';
import '../../core/session/language_cubit.dart';
import '../../core/usecases/usecase.dart';
import '../../app/session_restore.dart';
import '../../features/account/data/repositories/api_account_repository.dart';
import '../../features/account/data/session_api.dart';
import '../../features/account/domain/repositories/account_repository.dart';
import '../../features/account/presentation/bloc/account_cubit.dart';
import '../../features/auth/data/repositories/api_auth_repository.dart';
import '../../features/auth/data/repositories/api_password_reset_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/repositories/password_reset_repository.dart';
import '../../features/auth/domain/usecases/request_otp.dart';
import '../../features/auth/domain/usecases/reset_password.dart';
import '../../features/auth/domain/usecases/sign_in_with_email.dart';
import '../../features/auth/domain/usecases/sign_in_with_facebook.dart';
import '../../features/auth/domain/usecases/sign_in_with_google.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/domain/usecases/sign_up_with_email.dart';
import '../../features/auth/domain/usecases/verify_email.dart';
import '../../features/auth/domain/usecases/verify_otp.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/forgot_password_bloc.dart';
import '../../features/catalog/data/datasources/catalog_local_data_source.dart';
import '../../features/catalog/data/repositories/catalog_repository_impl.dart';
import '../../features/catalog/domain/entities/app_language.dart';
import '../../features/catalog/domain/entities/learning_language.dart';
import '../../features/catalog/domain/entities/learning_skill.dart';
import '../../features/catalog/domain/repositories/catalog_repository.dart';
import '../../features/catalog/domain/usecases/fetch_app_languages.dart';
import '../../features/catalog/domain/usecases/fetch_learning_languages.dart';
import '../../features/catalog/domain/usecases/fetch_learning_skills.dart';
import '../../features/chinese/writing/data/repositories/asset_chinese_writing_repository.dart';
import '../../features/chinese/writing/domain/repositories/chinese_writing_repository.dart';
import '../../features/chinese/writing/presentation/bloc/chinese_writing_check_cubit.dart';
import '../../features/chinese/writing/presentation/bloc/chinese_writing_cubit.dart';
import '../../features/english/lessons/data/datasources/english_lessons_local_data_source.dart';
import '../../features/english/lessons/data/repositories/english_lessons_repository_impl.dart';
import '../../features/english/lessons/domain/repositories/english_lessons_repository.dart';
import '../../features/english/lessons/domain/usecases/fetch_english_lessons.dart';
import '../../features/english/lessons/domain/usecases/fetch_english_practice_lesson.dart';
import '../../features/english/lessons/domain/usecases/fetch_english_topics.dart';
import '../../features/english/lessons/presentation/bloc/english_lessons_cubit.dart';
import '../../features/english/lessons/presentation/bloc/english_topics_cubit.dart';
import '../../features/english/vocabulary/data/datasources/english_vocabulary_local_data_source.dart';
import '../../features/english/vocabulary/data/repositories/english_vocabulary_repository_impl.dart';
import '../../features/english/vocabulary/domain/repositories/english_vocabulary_repository.dart';
import '../../features/english/vocabulary/domain/usecases/fetch_english_vocabulary_words.dart';
import '../../features/english/vocabulary/presentation/bloc/english_vocabulary_bloc.dart';
import '../../features/japanese/lessons/data/datasources/japanese_lessons_local_data_source.dart';
import '../../features/japanese/lessons/data/repositories/japanese_lessons_repository_impl.dart';
import '../../features/japanese/lessons/domain/repositories/japanese_lessons_repository.dart';
import '../../features/japanese/lessons/domain/usecases/fetch_japanese_lessons.dart';
import '../../features/japanese/lessons/domain/usecases/fetch_japanese_practice_lesson.dart';
import '../../features/japanese/lessons/domain/usecases/fetch_japanese_topics.dart';
import '../../features/japanese/lessons/presentation/bloc/japanese_lessons_cubit.dart';
import '../../features/japanese/lessons/presentation/bloc/japanese_topics_cubit.dart';
import '../../features/japanese/vocabulary/data/datasources/japanese_vocabulary_local_data_source.dart';
import '../../features/japanese/vocabulary/data/repositories/japanese_vocabulary_repository_impl.dart';
import '../../features/japanese/vocabulary/domain/repositories/japanese_vocabulary_repository.dart';
import '../../features/japanese/vocabulary/domain/usecases/fetch_japanese_vocabulary_words.dart';
import '../../features/japanese/vocabulary/presentation/bloc/japanese_vocabulary_bloc.dart';
import '../../features/japanese/writing/data/repositories/asset_japanese_stroke_repository.dart';
import '../../features/japanese/writing/data/repositories/in_memory_kanji_repository.dart';
import '../../features/japanese/writing/data/repositories/in_memory_writing_repository.dart';
import '../../features/japanese/writing/domain/repositories/japanese_stroke_repository.dart';
import '../../features/japanese/writing/domain/repositories/kanji_repository.dart';
import '../../features/japanese/writing/domain/repositories/writing_repository.dart';
import '../../features/japanese/writing/domain/usecases/fetch_kanji_list.dart';
import '../../features/japanese/writing/domain/usecases/fetch_writing_characters.dart';
import '../../features/japanese/writing/presentation/bloc/japanese_writing_check_cubit.dart';
import '../../features/japanese/writing/presentation/bloc/kanji_list_cubit.dart';
import '../../features/japanese/writing/presentation/bloc/writing_practice_cubit.dart';
import '../../features/profile/data/repositories/in_memory_progress_repository.dart';
import '../../features/profile/domain/repositories/progress_repository.dart';
import '../../features/quiz/domain/entities/quiz_question.dart';
import '../../features/quiz/domain/usecases/record_lesson_completed.dart';
import '../../features/quiz/presentation/bloc/quiz_bloc.dart';
import '../../features/reminders/data/repositories/in_memory_reminder_repository.dart';
import '../../features/reminders/data/services/logging_reminder_scheduler.dart';
import '../../features/reminders/domain/repositories/reminder_repository.dart';
import '../../features/reminders/domain/services/reminder_scheduler.dart';
import '../../features/reminders/domain/usecases/load_reminder_settings.dart';
import '../../features/reminders/domain/usecases/save_reminder_settings.dart';
import '../../features/reminders/presentation/bloc/reminders_cubit.dart';
import '../../features/settings/data/repositories/in_memory_locale_repository.dart';
import '../../features/settings/domain/repositories/locale_repository.dart';
import '../../features/settings/domain/usecases/load_locale.dart';
import '../../features/settings/domain/usecases/save_locale.dart';
import '../../features/settings/presentation/bloc/locale_cubit.dart';
import '../../features/learning/data/api_study_repository.dart';
import '../../features/learning/data/just_audio_sound_player.dart';
import '../../features/learning/data/prefs_study_store.dart';
import '../../features/learning/domain/repositories/study_repository.dart';
import '../../features/learning/domain/repositories/study_store.dart';
import '../../features/learning/domain/services/sound_player.dart';
import '../../features/learning/presentation/bloc/sync_cubit.dart';
import '../../features/learning_path/data/datasources/learning_path_local_data_source.dart';
import '../../features/learning_path/data/repositories/learning_path_repository_impl.dart';
import '../../features/learning_path/domain/repositories/learning_path_repository.dart';
import '../../features/learning_path/domain/usecases/fetch_learning_path.dart';
import '../../features/learning_path/presentation/bloc/learning_path_cubit.dart';
import '../../features/study/data/datasources/study_topics_local_data_source.dart';
import '../../features/study/data/repositories/study_topics_repository_impl.dart';
import '../../features/study/domain/repositories/study_topics_repository.dart';
import '../../features/study/domain/usecases/fetch_study_lessons.dart';
import '../../features/study/domain/usecases/fetch_study_topics.dart';
import '../../features/study/presentation/bloc/study_lessons_cubit.dart';
import '../../features/study/presentation/bloc/study_topics_cubit.dart';

final getIt = GetIt.instance;

/// Wires every cross-cutting service. Called once from `main()` before
/// `runApp`. Stub/in-memory implementations are registered today — swap a
/// single line here to point at a live API or persistence layer.
///
/// Repositories are **singletons** (not factories) because some of them hold
/// state that must be shared app-wide: a single `ProgressRepository` instance
/// is what keeps the results of every quiz together. Treat that constraint as
/// load-bearing.
void setupServiceLocator() {
  // ── Session ────────────────────────────────────────────────────────────
  getIt.registerLazySingleton<CurrentUser>(() => CurrentUser());

  // ── Network ────────────────────────────────────────────────────────────
  getIt.registerLazySingleton<DioClient>(
    () => DioClient(baseUrl: AppConstants.apiBaseUrl),
  );
  getIt.registerLazySingleton<SessionApi>(
    () => SessionApi(
      getIt<DioClient>().dio,
      const FlutterSecureStorage(),
      onSessionExpired: signOutIfRevoked,
    ),
  );

  // ── Data sources ───────────────────────────────────────────────────────
  getIt.registerLazySingleton<EnglishLessonsLocalDataSource>(
    () => const InMemoryEnglishLessonsDataSource(),
  );
  getIt.registerLazySingleton<JapaneseLessonsLocalDataSource>(
    () => const InMemoryJapaneseLessonsDataSource(),
  );
  getIt.registerLazySingleton<EnglishVocabularyLocalDataSource>(
    () => const InMemoryEnglishVocabularyDataSource(),
  );
  getIt.registerLazySingleton<JapaneseVocabularyLocalDataSource>(
    () => const InMemoryJapaneseVocabularyDataSource(),
  );
  getIt.registerLazySingleton<StudyTopicsLocalDataSource>(
    () => const InMemoryStudyTopicsDataSource(),
  );
  getIt.registerLazySingleton<LearningPathLocalDataSource>(
    () => const InMemoryLearningPathDataSource(),
  );
  getIt.registerLazySingleton<CatalogLocalDataSource>(
    () => const MockCatalogDataSource(),
  );

  // ── Repositories (singletons; some hold shared in-memory state) ───────
  getIt.registerLazySingleton<AuthRepository>(
    () => ApiAuthRepository(
      getIt<DioClient>().dio,
      const FlutterSecureStorage(),
      platform: defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
    ),
  );
  getIt.registerLazySingleton<AccountRepository>(
    () => ApiAccountRepository(getIt(), const FlutterSecureStorage()),
  );
  getIt.registerLazySingleton<StudyRepository>(
    () => ApiStudyRepository(getIt()),
  );
  getIt.registerLazySingleton<StudyStore>(() => const PrefsStudyStore());
  getIt.registerLazySingleton<SoundPlayer>(
    () => JustAudioSoundPlayer(baseUrl: AppConstants.apiBaseUrl),
  );
  getIt.registerLazySingleton<PasswordResetRepository>(
    () => ApiPasswordResetRepository(getIt<DioClient>().dio),
  );
  getIt.registerLazySingleton<EnglishLessonsRepository>(
    () => EnglishLessonsRepositoryImpl(getIt<EnglishLessonsLocalDataSource>()),
  );
  getIt.registerLazySingleton<JapaneseLessonsRepository>(
    () =>
        JapaneseLessonsRepositoryImpl(getIt<JapaneseLessonsLocalDataSource>()),
  );
  getIt.registerLazySingleton<ProgressRepository>(
    () => InMemoryProgressRepository(),
  );
  getIt.registerLazySingleton<ReminderRepository>(
    () => InMemoryReminderRepository(),
  );
  getIt.registerLazySingleton<ReminderScheduler>(
    () => const LoggingReminderScheduler(),
  );
  getIt.registerLazySingleton<LocaleRepository>(
    () => InMemoryLocaleRepository(),
  );
  getIt.registerLazySingleton<EnglishVocabularyRepository>(
    () => EnglishVocabularyRepositoryImpl(
      getIt<EnglishVocabularyLocalDataSource>(),
    ),
  );
  getIt.registerLazySingleton<JapaneseVocabularyRepository>(
    () => JapaneseVocabularyRepositoryImpl(
      getIt<JapaneseVocabularyLocalDataSource>(),
    ),
  );
  getIt.registerLazySingleton<KanjiRepository>(
    () => const InMemoryKanjiRepository(),
  );
  getIt.registerLazySingleton<WritingRepository>(
    () => const InMemoryWritingRepository(),
  );
  getIt.registerLazySingleton<JapaneseStrokeRepository>(
    () => const AssetJapaneseStrokeRepository(),
  );
  getIt.registerLazySingleton<ChineseWritingRepository>(
    () => const AssetChineseWritingRepository(),
  );
  getIt.registerLazySingleton<StudyTopicsRepository>(
    () => StudyTopicsRepositoryImpl(getIt<StudyTopicsLocalDataSource>()),
  );
  getIt.registerLazySingleton<LearningPathRepository>(
    () => LearningPathRepositoryImpl(getIt<LearningPathLocalDataSource>()),
  );
  getIt.registerLazySingleton<CatalogRepository>(
    () => CatalogRepositoryImpl(getIt<CatalogLocalDataSource>()),
  );

  // ── Use cases ──────────────────────────────────────────────────────────
  // auth
  getIt.registerFactory(() => SignInWithEmailUseCase(getIt()));
  getIt.registerFactory(() => SignUpWithEmailUseCase(getIt()));
  getIt.registerFactory(() => VerifyEmailUseCase(getIt()));
  getIt.registerFactory(() => SignInWithGoogleUseCase(getIt()));
  getIt.registerFactory(() => SignInWithFacebookUseCase(getIt()));
  getIt.registerFactory(() => SignOutUseCase(getIt()));
  getIt.registerFactory(() => RequestOtpUseCase(getIt()));
  getIt.registerFactory(() => VerifyOtpUseCase(getIt()));
  getIt.registerFactory(() => ResetPasswordUseCase(getIt()));
  // english lessons
  getIt.registerFactory(() => FetchEnglishTopicsUseCase(getIt()));
  getIt.registerFactory(() => FetchEnglishLessonsUseCase(getIt()));
  getIt.registerFactory(() => FetchEnglishPracticeLessonUseCase(getIt()));
  // japanese lessons
  getIt.registerFactory(() => FetchJapaneseTopicsUseCase(getIt()));
  getIt.registerFactory(() => FetchJapaneseLessonsUseCase(getIt()));
  getIt.registerFactory(() => FetchJapanesePracticeLessonUseCase(getIt()));
  // progress (written by the quiz)
  getIt.registerFactory(() => RecordLessonCompletedUseCase(getIt()));
  // reminders
  getIt.registerFactory(() => LoadReminderSettingsUseCase(getIt()));
  getIt.registerFactory(() => SaveReminderSettingsUseCase(getIt(), getIt()));
  // settings (locale)
  getIt.registerFactory(() => LoadLocaleUseCase(getIt()));
  getIt.registerFactory(() => SaveLocaleUseCase(getIt()));
  // vocabulary / kanji / writing
  getIt.registerFactory(() => FetchEnglishVocabularyWordsUseCase(getIt()));
  getIt.registerFactory(() => FetchJapaneseVocabularyWordsUseCase(getIt()));
  getIt.registerFactory(() => FetchKanjiListUseCase(getIt()));
  getIt.registerFactory(() => FetchWritingCharactersUseCase(getIt()));
  // study (themed topics)
  getIt.registerFactory(() => FetchStudyTopicsUseCase(getIt()));
  getIt.registerFactory(() => FetchStudyLessonsUseCase(getIt()));
  // learning path
  getIt.registerFactory(() => FetchLearningPathUseCase(getIt()));
  // catalog (app languages, learning languages, learning skills)
  getIt.registerFactory(() => FetchAppLanguagesUseCase(getIt()));
  getIt.registerFactory(() => FetchLearningLanguagesUseCase(getIt()));
  getIt.registerFactory(() => FetchLearningSkillsUseCase(getIt()));

  // ── App-wide Blocs (single instance for the whole app lifetime) ───────
  // LocaleCubit drives MaterialApp.locale; AccountCubit drives the theme and
  // the study languages; LanguageCubit is the learning-session language
  // other features (vocabulary deck) filter by.
  getIt.registerLazySingleton<LocaleCubit>(
    () => LocaleCubit(
      loadLocale: getIt(),
      saveLocale: getIt(),
      defaultLanguage: getIt<List<AppLanguage>>().firstWhere(
        (l) => l.code == 'vi',
      ),
    )..load(),
  );
  getIt.registerLazySingleton<AccountCubit>(
    () => AccountCubit(getIt(), getIt()),
    dispose: (cubit) => cubit.close(),
  );
  getIt.registerLazySingleton<LanguageCubit>(() => LanguageCubit());
  getIt.registerLazySingleton<SyncCubit>(
    () => SyncCubit(getIt(), getIt(), getIt()),
    dispose: (cubit) => cubit.close(),
  );

  // ── Page-scoped Blocs/Cubits (new instance per page) ──────────────────
  // AuthBloc is mode-scoped: LoginPage resolves with `AuthMode.login`,
  // RegisterPage with `AuthMode.register`. The mode picks which submit
  // path runs (signInWithEmail vs signUpWithEmail) and enables the
  // confirm-password and consent gates in `canSubmit`.
  getIt.registerFactoryParam<AuthBloc, AuthMode, void>(
    (mode, _) => AuthBloc(
      signInWithEmail: getIt(),
      signUpWithEmail: getIt(),
      verifyEmail: getIt(),
      signInWithGoogle: getIt(),
      signInWithFacebook: getIt(),
      signOut: getIt(),
      initialMode: mode,
    ),
  );
  getIt.registerFactory<ForgotPasswordBloc>(
    () => ForgotPasswordBloc(
      requestOtp: getIt(),
      verifyOtp: getIt(),
      resetPassword: getIt(),
    ),
  );
  getIt.registerFactory<EnglishTopicsCubit>(() => EnglishTopicsCubit(getIt()));
  getIt.registerFactory<EnglishLessonsCubit>(
    () => EnglishLessonsCubit(getIt()),
  );
  getIt.registerFactory<JapaneseTopicsCubit>(
    () => JapaneseTopicsCubit(getIt()),
  );
  getIt.registerFactory<JapaneseLessonsCubit>(
    () => JapaneseLessonsCubit(getIt()),
  );
  // QuizBloc binds to a specific question list at construction. Use
  // `getIt<QuizBloc>(param1: questions)` from the route builder.
  getIt.registerFactoryParam<QuizBloc, List<QuizQuestion>, void>(
    (questions, _) =>
        QuizBloc(questions: questions, recordLessonCompleted: getIt()),
  );
  getIt.registerFactory<EnglishVocabularyBloc>(
    () => EnglishVocabularyBloc(getIt()),
  );
  getIt.registerFactory<JapaneseVocabularyBloc>(
    () => JapaneseVocabularyBloc(getIt()),
  );
  getIt.registerFactory<RemindersCubit>(
    () => RemindersCubit(load: getIt(), save: getIt()),
  );
  getIt.registerFactory<KanjiListCubit>(() => KanjiListCubit(getIt()));
  getIt.registerFactory<WritingPracticeCubit>(
    () => WritingPracticeCubit(getIt()),
  );
  getIt.registerFactory<JapaneseWritingCheckCubit>(
    () => JapaneseWritingCheckCubit(getIt()),
  );
  getIt.registerFactory<ChineseWritingCubit>(
    () => ChineseWritingCubit(getIt()),
  );
  getIt.registerFactory<ChineseWritingCheckCubit>(
    () => ChineseWritingCheckCubit(getIt()),
  );
  getIt.registerFactory<StudyTopicsCubit>(() => StudyTopicsCubit(getIt()));
  getIt.registerFactory<StudyLessonsCubit>(() => StudyLessonsCubit(getIt()));
  getIt.registerFactory<LearningPathCubit>(() => LearningPathCubit(getIt()));
}

/// Fetches the reference catalogs (display languages, learning languages,
/// skill tracks) once and registers them as eager singletons, so the rest of
/// the app can read them synchronously — `getIt<List<LearningSkill>>()` —
/// the same way the old hardcoded enums worked, without a loading state.
/// Must run after [setupServiceLocator] and be awaited before `runApp`.
Future<void> loadCatalog() async {
  final appLanguages = await getIt<FetchAppLanguagesUseCase>()(
    const NoParams(),
  );
  final learningLanguages = await getIt<FetchLearningLanguagesUseCase>()(
    const NoParams(),
  );
  final learningSkills = await getIt<FetchLearningSkillsUseCase>()(
    const NoParams(),
  );

  getIt.registerSingleton<List<AppLanguage>>(
    appLanguages.fold((_) => const [], (v) => v),
  );
  getIt.registerSingleton<List<LearningLanguage>>(
    learningLanguages.fold((_) => const [], (v) => v),
  );
  getIt.registerSingleton<List<LearningSkill>>(
    learningSkills.fold((_) => const [], (v) => v),
  );
}

/// Resets the locator between widget tests. Without this, the second test in
/// a file would see singletons from the first test.
Future<void> resetServiceLocator() async {
  await getIt.reset();
}
