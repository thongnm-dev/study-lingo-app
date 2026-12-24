import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/show_message.dart';
import '../../../../core/widgets/unsaved_changes_guard.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/presentation/bloc/account_cubit.dart';

/// "Chỉnh sửa hồ sơ": changes the display name.
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final String _initial = context
      .read<AccountCubit>()
      .state
      .account!
      .displayName;
  late final _name = TextEditingController(text: _initial);
  bool _saving = false;

  bool get _isDirty => _name.text.trim() != _initial;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final saved = await trySave(
      context,
      () => context.read<AccountCubit>().update(displayName: _name.text.trim()),
    );
    if (!mounted) return;
    if (saved) {
      showMessage(context, AppLocalizations.of(context).editProfileSaved);
      context.pop();
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return UnsavedChangesGuard(
      isDirty: _isDirty,
      isBlocked: _saving,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(AppIcons.arrowBack),
            onPressed: () => UnsavedChangesGuard.maybePop(
              context,
              isDirty: _isDirty,
              isBlocked: _saving,
            ),
          ),
          title: Text(l10n.editProfileTitle),
        ),
        body: PageBody(
          maxWidth: 480,
          children: [
            const SizedBox(height: 8),
            TextField(
              controller: _name,
              maxLength: 50,
              autofillHints: const [AutofillHints.name],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l10n.editProfileNameLabel,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _isDirty && !_saving && _name.text.trim().isNotEmpty
                  ? _save
                  : null,
              child: Text(l10n.editProfileSave),
            ),
          ],
        ),
      ),
    );
  }
}
