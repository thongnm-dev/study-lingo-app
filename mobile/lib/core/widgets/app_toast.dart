import 'dart:async';

import 'package:flutter/material.dart';

import '../constants/app_icons.dart';
import '../theme/app_palette.dart';

/// Semantic variants for [AppToast]; each maps to a leading icon and an accent
/// color drawn from the app's status palette.
enum AppToastType { success, error, warning, info }

/// App-wide toast notifications.
///
/// A lightweight, auto-dismissing message shown in a floating card near the top
/// of the screen. Rendered in the root [Overlay] so it survives page
/// transitions — a success toast stays visible after navigating away.
///
/// Prefer this over `AlertDialog`/`SnackBar` for transient feedback:
///
/// ```dart
/// AppToast.success(context, l10n.registerSuccess);
/// AppToast.error(context, l10n.registerFailed);
/// ```
abstract final class AppToast {
  static OverlayEntry? _current;

  /// Shows a green success toast.
  static void success(BuildContext context, String message) =>
      show(context, message, type: AppToastType.success);

  /// Shows a red error toast.
  static void error(BuildContext context, String message) =>
      show(context, message, type: AppToastType.error);

  /// Shows an amber warning toast.
  static void warning(BuildContext context, String message) =>
      show(context, message, type: AppToastType.warning);

  /// Shows a blue info toast.
  static void info(BuildContext context, String message) =>
      show(context, message, type: AppToastType.info);

  /// Shows [message] as a toast of [type]. Any visible toast is removed first
  /// so only one is on screen at a time.
  static void show(
    BuildContext context,
    String message, {
    AppToastType type = AppToastType.info,
    Duration duration = const Duration(seconds: 5),
  }) {
    final overlay = Overlay.of(context, rootOverlay: true);
    _current?.remove();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _AppToastView(
        message: message,
        type: type,
        duration: duration,
        onDismissed: () {
          if (_current == entry) _current = null;
          entry.remove();
        },
      ),
    );

    _current = entry;
    overlay.insert(entry);
  }
}

class _AppToastView extends StatefulWidget {
  final String message;
  final AppToastType type;
  final Duration duration;
  final VoidCallback onDismissed;

  const _AppToastView({
    required this.message,
    required this.type,
    required this.duration,
    required this.onDismissed,
  });

  @override
  State<_AppToastView> createState() => _AppToastViewState();
}

class _AppToastViewState extends State<_AppToastView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );
  Timer? _dismissTimer;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _dismissTimer = Timer(widget.duration, _hide);
  }

  Future<void> _hide() async {
    _dismissTimer?.cancel();
    if (!mounted) return;
    await _controller.reverse();
    widget.onDismissed();
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final config = _AppToastConfig.of(widget.type, context);
    final animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Semantics(
                liveRegion: true,
                child: FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, -0.4),
                      end: Offset.zero,
                    ).animate(animation),
                    child: Material(
                      color: Colors.transparent,
                      child: GestureDetector(
                        onTap: _hide,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainer,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: config.color.withValues(alpha: 0.3),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(config.icon, color: config.color, size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  widget.message,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Icon + accent color for each [AppToastType].
class _AppToastConfig {
  final IconData icon;
  final Color color;

  const _AppToastConfig(this.icon, this.color);

  static _AppToastConfig of(AppToastType type, BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    switch (type) {
      case AppToastType.success:
        return _AppToastConfig(AppIcons.checkCircle, context.palette.success);
      case AppToastType.error:
        return _AppToastConfig(AppIcons.cancel, colorScheme.error);
      case AppToastType.warning:
        return _AppToastConfig(AppIcons.errorOutline, context.palette.warning);
      case AppToastType.info:
        return _AppToastConfig(AppIcons.info, colorScheme.onPrimaryContainer);
    }
  }
}
