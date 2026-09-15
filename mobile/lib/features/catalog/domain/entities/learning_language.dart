import 'package:equatable/equatable.dart';

/// A language the user can study, configured server-side (see
/// [CatalogRepository]) so new languages can be added without an app
/// release. Used to route between the english/japanese feature slices, drive
/// the session-aware vocabulary deck filter, and label cross-language entry
/// points like the practice picker.
class LearningLanguage extends Equatable {
  const LearningLanguage({
    required this.code,
    required this.labelEn,
    required this.labelVi,
    required this.nativeName,
    required this.iconKey,
  });

  /// BCP-47-ish language code.
  final String code;

  /// English name of the language.
  final String labelEn;

  /// Vietnamese name of the language (for UI chrome).
  final String labelVi;

  /// The language's own name (e.g. 日本語).
  final String nativeName;

  /// Presentation-layer icon lookup key (see `AppIcons`). Kept as a plain
  /// string here so this entity stays free of any Flutter dependency.
  final String iconKey;

  @override
  List<Object?> get props => [code, labelEn, labelVi, nativeName, iconKey];
}
