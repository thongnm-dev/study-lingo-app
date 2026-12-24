import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Holds the place of content while it loads. Stays empty for the first 300 ms
/// so a fast load does not flash.
class Loading extends StatefulWidget {
  const Loading({super.key, required this.child});

  /// Usually [SkeletonBox]es laid out like the content.
  final Widget child;

  @override
  State<Loading> createState() => _LoadingState();
}

class _LoadingState extends State<Loading> {
  bool _visible = false;
  late final Timer _timer = Timer(
    const Duration(milliseconds: 300),
    () => setState(() => _visible = true),
  );

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).loading,
    child: Visibility.maintain(visible: _visible, child: widget.child),
  );
}

/// A still gray block, as tall as what it stands for.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.height, this.radius = 20});

  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.outlineVariant,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

/// Blocks under each other, one for each of [heights].
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, required this.heights});

  final List<double> heights;

  @override
  Widget build(BuildContext context) => Loading(
    child: Column(
      children: [
        for (final height in heights)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SkeletonBox(height: height),
          ),
      ],
    ),
  );
}
