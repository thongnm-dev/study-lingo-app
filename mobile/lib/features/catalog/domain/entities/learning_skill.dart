import 'package:equatable/equatable.dart';

/// One of the skill tracks a language is split into (grammar, vocabulary,
/// …), configured server-side (see [CatalogRepository]) so tracks can be
/// added or relabeled without an app release.
class LearningSkill extends Equatable {
  const LearningSkill({
    required this.code,
    required this.label,
    required this.iconKey,
  });

  /// Stable identifier (e.g. `grammar`, `listeningSpeaking`).
  final String code;

  /// Vietnamese display name.
  final String label;

  /// Presentation-layer icon lookup key (see `AppIcons`). Kept as a plain
  /// string here so this entity stays free of any Flutter dependency.
  final String iconKey;

  @override
  List<Object?> get props => [code, label, iconKey];
}
