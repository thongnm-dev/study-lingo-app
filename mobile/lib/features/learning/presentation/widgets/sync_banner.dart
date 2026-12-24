import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/sync_cubit.dart';

/// Tells that finished lessons are only on this device so far.
class SyncBanner extends StatelessWidget {
  const SyncBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final waiting = context.watch<SyncCubit>().state.waiting;
    if (waiting == 0) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            const Icon(AppIcons.refresh, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(AppLocalizations.of(context).studyWaiting(waiting)),
            ),
          ],
        ),
      ),
    );
  }
}
