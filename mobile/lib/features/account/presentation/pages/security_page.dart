import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../../config/di/service_locator.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../core/widgets/try_save.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';

/// Changes the password and lists the signed-in devices.
class SecurityPage extends StatefulWidget {
  const SecurityPage({super.key});

  @override
  State<SecurityPage> createState() => _SecurityPageState();
}

class _SecurityPageState extends State<SecurityPage> {
  final _repository = getIt<AccountRepository>();
  late Future<List<Device>> _devices = _repository.devices();

  void _reload() => setState(() {
    _devices = _repository.devices();
  });

  Future<void> _signOut(Device device) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirm(
      context,
      title: l10n.deviceSignOutTitle,
      body: l10n.deviceSignOutBody(l10n.deviceName(device)),
      action: l10n.settingsLogout,
    );
    if (!confirmed || !mounted) return;
    await trySave(context, () => _repository.signOutDevice(device.id));
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsSecurity)),
      body: PageBody(
        maxWidth: 560,
        children: [
          _PasswordForm(repository: _repository, onChanged: _reload),
          const SizedBox(height: 32),
          Text(l10n.devicesTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          FutureBuilder(
            future: _devices,
            builder: (context, snapshot) => switch (snapshot) {
              AsyncSnapshot(:final AuthException error) => ErrorRetryView(
                message: error.message,
                onRetry: _reload,
              ),
              AsyncSnapshot(data: final devices?) => Column(
                children: [
                  for (final device in [
                    ...devices.where((d) => d.current),
                    ...devices.where((d) => !d.current),
                  ])
                    _DeviceTile(
                      device: device,
                      onSignOut: () => _signOut(device),
                    ),
                ],
              ),
              _ => const SkeletonList(heights: [64, 64]),
            },
          ),
        ],
      ),
    );
  }
}

class _PasswordForm extends StatefulWidget {
  const _PasswordForm({required this.repository, required this.onChanged});

  final AccountRepository repository;
  final VoidCallback onChanged;

  @override
  State<_PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends State<_PasswordForm> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  Map<String, String> _errors = const {};
  bool _saving = false;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  bool get _canSave =>
      !_saving && _current.text.isNotEmpty && _next.text.length >= 8;

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _errors = const {};
    });
    try {
      await widget.repository.changePassword(
        current: _current.text,
        next: _next.text,
      );
      TextInput.finishAutofillContext();
      _current.clear();
      _next.clear();
      widget.onChanged();
      if (mounted) {
        AppToast.success(context, AppLocalizations.of(context).passwordChanged);
      }
    } on AuthException catch (e) {
      _errors = e.fields;
      if (mounted && e.fields.isEmpty) AppToast.error(context, e.message);
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PasswordField(
            controller: _current,
            label: l10n.passwordCurrent,
            autofillHint: AutofillHints.password,
            error: _errors['currentPassword'],
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 16),
          _PasswordField(
            controller: _next,
            label: l10n.passwordNew,
            autofillHint: AutofillHints.newPassword,
            error: _errors['password'],
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _canSave ? _save : null,
            child: Text(l10n.passwordSave),
          ),
        ],
      ),
    );
  }
}

class _PasswordField extends StatefulWidget {
  const _PasswordField({
    required this.controller,
    required this.label,
    required this.autofillHint,
    required this.error,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String autofillHint;
  final String? error;
  final VoidCallback onChanged;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LabeledField(
      label: widget.label,
      child: TextField(
        controller: widget.controller,
        obscureText: _obscure,
        maxLength: 128,
        autofillHints: [widget.autofillHint],
        onChanged: (_) => widget.onChanged(),
        decoration: InputDecoration(
          error: widget.error == null ? null : FieldError(widget.error!),
          counterText: '',
          suffixIcon: IconButton(
            tooltip: _obscure ? l10n.passwordShow : l10n.passwordHide,
            icon: Icon(_obscure ? AppIcons.visibility : AppIcons.visibilityOff),
            onPressed: () => setState(() => _obscure = !_obscure),
          ),
        ),
      ),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  const _DeviceTile({required this.device, required this.onSignOut});

  final Device device;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final time = DateFormat.yMd(
      Localizations.localeOf(context).languageCode,
    ).add_Hm();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        device.platform == 'web' ? AppIcons.computer : AppIcons.mobile,
      ),
      title: Text(l10n.deviceName(device)),
      subtitle: Text(
        device.current
            ? l10n.deviceCurrent
            : l10n.deviceDates(
                time.format(device.createdAt.toLocal()),
                time.format(device.lastSeenAt.toLocal()),
              ),
      ),
      trailing: device.current
          ? null
          : TextButton(onPressed: onSignOut, child: Text(l10n.settingsLogout)),
    );
  }
}

extension on AppLocalizations {
  String deviceName(Device device) => switch (device.platform) {
    'ios' => deviceIos,
    'android' => deviceAndroid,
    _ => deviceWeb,
  };
}
