import 'package:equatable/equatable.dart';

/// One of the app's display (chrome) languages, configured server-side (see
/// [CatalogRepository]) so languages can be added or relabeled without an app
/// release. Distinct from [LearningLanguage] — this is the UI locale, not
/// what the user is studying.
class AppLanguage extends Equatable {
  const AppLanguage({
    required this.code,
    required this.nativeLabel,
    required this.iconKey,
  });

  /// ISO 639-1 code, matching the ARB locales in `lib/l10n/`.
  final String code;

  /// The language's own name (endonym), shown as-is regardless of the
  /// current locale.
  final String nativeLabel;

  /// Presentation-layer icon lookup key (see `AppIcons`). Kept as a plain
  /// string here so this entity stays free of any Flutter dependency.
  final String iconKey;

  @override
  List<Object?> get props => [code, nativeLabel, iconKey];
}
