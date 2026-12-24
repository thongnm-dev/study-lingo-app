import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../../config/di/service_locator.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/show_message.dart';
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
                  for (final device in devices)
                    _DeviceTile(
                      device: device,
                      onSignOut: () async {
                        await trySave(
                          context,
                          () => _repository.signOutDevice(device.id),
                        );
                        if (mounted) _reload();
                      },
                    ),
                ],
              ),
              _ => const Center(child: CircularProgressIndicator()),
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
        showMessage(context, AppLocalizations.of(context).passwordChanged);
      }
    } on AuthException catch (e) {
      _errors = e.fields;
      if (mounted && e.fields.isEmpty) showMessage(context, e.message);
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
    return TextField(
      controller: widget.controller,
      obscureText: _obscure,
      maxLength: 128,
      autofillHints: [widget.autofillHint],
      onChanged: (_) => widget.onChanged(),
      decoration: InputDecoration(
        labelText: widget.label,
        errorText: widget.error,
        errorMaxLines: 3,
        counterText: '',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        suffixIcon: IconButton(
          tooltip: _obscure ? l10n.passwordShow : l10n.passwordHide,
          icon: Icon(_obscure ? AppIcons.visibility : AppIcons.visibilityOff),
          onPressed: () => setState(() => _obscure = !_obscure),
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
    final day = DateFormat.yMd(Localizations.localeOf(context).languageCode);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        device.platform == 'web' ? AppIcons.computer : AppIcons.mobile,
      ),
      title: Text(switch (device.platform) {
        'ios' => l10n.deviceIos,
        'android' => l10n.deviceAndroid,
        _ => l10n.deviceWeb,
      }),
      subtitle: Text(
        device.current
            ? l10n.deviceCurrent
            : l10n.deviceDates(
                day.format(device.createdAt.toLocal()),
                day.format(device.lastSeenAt.toLocal()),
              ),
      ),
      trailing: device.current
          ? null
          : TextButton(onPressed: onSignOut, child: Text(l10n.settingsLogout)),
    );
  }
}
