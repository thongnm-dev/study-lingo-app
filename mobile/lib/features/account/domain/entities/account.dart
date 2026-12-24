import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart' show ThemeMode;

enum TextSize {
  medium(1),
  large(1.125),
  xlarge(1.25);

  const TextSize(this.scale);

  final double scale;
}

class AccountSettings extends Equatable {
  const AccountSettings({
    this.theme = ThemeMode.system,
    this.textSize = TextSize.medium,
    this.reduceMotion = false,
    this.soundEffects = true,
    this.autoplayAudio = true,
  });

  final ThemeMode theme;
  final TextSize textSize;
  final bool reduceMotion;

  /// A short sound after each answer.
  final bool soundEffects;

  /// Plays a recording as soon as its card opens.
  final bool autoplayAudio;

  @override
  List<Object?> get props => [
    theme,
    textSize,
    reduceMotion,
    soundEffects,
    autoplayAudio,
  ];
}

class Account extends Equatable {
  const Account({
    required this.id,
    required this.email,
    required this.displayName,
    required this.timezone,
    this.settings = const AccountSettings(),
  });

  final String id;
  final String email;
  final String displayName;

  /// Sign-up only asks for an email, so the server starts with its first part.
  bool get hasName => displayName != email.split('@').first;

  /// IANA name; decides when a study day starts.
  final String timezone;
  final AccountSettings settings;

  @override
  List<Object?> get props => [id, email, displayName, timezone, settings];
}

/// A signed-in device.
class Device extends Equatable {
  const Device({
    required this.id,
    required this.platform,
    required this.current,
    required this.createdAt,
    required this.lastSeenAt,
  });

  final String id;

  /// `web`, `ios` or `android`.
  final String platform;
  final bool current;
  final DateTime createdAt;
  final DateTime lastSeenAt;

  @override
  List<Object?> get props => [id, platform, current, createdAt, lastSeenAt];
}
