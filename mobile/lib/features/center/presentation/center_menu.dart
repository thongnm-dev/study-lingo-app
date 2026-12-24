import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../config/router/route_names.dart';
import '../../../l10n/app_localizations.dart';
import '../../learning/domain/entities/unit.dart';

typedef Localized = String Function(AppLocalizations l10n);

/// A section of a language center. It has an [icon] or, for scripts, a [glyph].
class CenterSection {
  const CenterSection({
    required this.slug,
    required this.label,
    required this.about,
    this.icon,
    this.selectedIcon,
    this.glyph,
    this.group,
    this.open,
    this.body,
    this.detail,
  }) : assert((icon == null) != (glyph == null));

  /// Last part of the path, after the language code.
  final String slug;
  final Localized label;

  /// What the learner will do here.
  final Localized about;
  final IconData? icon;
  final IconData? selectedIcon;
  final String? glyph;

  /// Heading above the section in the "More" sheet.
  final Localized? group;

  /// Opens a screen that already exists instead of the section page.
  final void Function(BuildContext context)? open;

  /// Content of the section page. Null shows that it is being built.
  final WidgetBuilder? body;

  /// Content of a page below the section, by the id of what it shows.
  final Widget Function(String id)? detail;
}

/// The navigation of one language center. Each language defines its own, so
/// the centers stay different on purpose.
class CenterMenu {
  const CenterMenu({
    required this.lang,
    required this.tabs,
    required this.more,
    required this.levelsTitle,
    required this.home,
    required this.parseRoadmap,
    required this.lessonRoute,
    required this.lesson,
    required this.practice,
    required this.review,
    this.exercises = const {},
  });

  final String lang;

  /// Shown in the bar after "Home". The last one is what sets the language
  /// apart.
  final List<CenterSection> tabs;

  /// Shown in the "More" sheet.
  final List<CenterSection> more;
  final Localized levelsTitle;

  /// The language's own part of the center home.
  final WidgetBuilder home;

  /// Reads the language's own path, for what to study next.
  final Roadmap Function(Json json) parseRoadmap;

  /// Where lessons are played, below the center.
  final String lessonRoute;
  final Widget Function(Map<String, String> ids) lesson;

  /// The exercises of one grammar point, by its id.
  final Widget Function(String id) practice;
  final WidgetBuilder review;

  /// Other full-screen exercises of the language, by their route below the
  /// center.
  final Map<String, Widget Function(Map<String, String> query)> exercises;

  List<CenterSection> get sections => [...tabs, ...more];

  String get path => RouteNames.center(lang);

  void openSection(BuildContext context, CenterSection section) =>
      section.open == null
      ? context.go(RouteNames.centerSection(lang, section.slug))
      : section.open!(context);
}
