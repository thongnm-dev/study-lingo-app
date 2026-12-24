import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/di/service_locator.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/presentation/bloc/account_cubit.dart';
import '../../domain/services/sound_player.dart';

/// Plays a recording. Shows nothing while there is none.
class ListenButton extends StatefulWidget {
  const ListenButton({
    super.key,
    required this.src,
    this.auto = false,
    this.label,
  });

  final String src;

  /// Plays at once when it appears, unless the learner turned that off.
  final bool auto;

  /// Makes it a wide button with this text.
  final String? label;

  @override
  State<ListenButton> createState() => _ListenButtonState();
}

class _ListenButtonState extends State<ListenButton> {
  final _player = getIt<SoundPlayer>();

  @override
  void initState() {
    super.initState();
    if (widget.auto &&
        widget.src.isNotEmpty &&
        context.read<AccountCubit>().state.settings.autoplayAudio) {
      _player.play(widget.src);
    }
  }

  @override
  void dispose() {
    if (widget.src.isNotEmpty) _player.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.src.isEmpty) return const SizedBox.shrink();
    void play() => _player.play(widget.src);
    return switch (widget.label) {
      final label? => OutlinedButton.icon(
        onPressed: play,
        icon: const Icon(AppIcons.sound),
        label: Text(label),
      ),
      null => IconButton(
        tooltip: AppLocalizations.of(context).studyListen,
        onPressed: play,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
        icon: const Icon(AppIcons.sound),
      ),
    };
  }
}
