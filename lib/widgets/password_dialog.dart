import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/api_service.dart';

/// Forgot password: 1) email a code  2) enter code and new password.
Future<void> showForgotPassword(BuildContext context) =>
    _open(context, const _PasswordDialog(forgot: true));

/// Change password (logged in): same OTP steps, with the account's email.
/// Returns true when the password was changed.
Future<bool> showChangePassword(BuildContext context) async {
  final done = await showDialog<String>(
    context: context,
    builder: (_) => const _PasswordDialog(forgot: false),
  );
  return done != null;
}

Future<void> _open(BuildContext context, Widget dialog) async {
  final messenger = ScaffoldMessenger.of(context);
  final done = await showDialog<String>(
    context: context,
    builder: (_) => dialog,
  );
  if (done != null) messenger.showSnackBar(SnackBar(content: Text(done)));
}

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog({required this.forgot});
  final bool forgot;
  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _codeSent = false;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (!widget.forgot) {
      _email.text = '${ApiService.instance.user?['email'] ?? ''}';
    }
  }

  @override
  void dispose() {
    for (final c in [_email, _code, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final sending = !_codeSent;
    String? problem;
    if (!email.contains('@')) {
      problem = 'Enter a valid email.';
    } else if (!sending && _password.text.length < 8) {
      problem = 'Use at least 8 characters.';
    } else if (!sending && _password.text != _confirm.text) {
      problem = 'Passwords do not match.';
    }
    if (problem != null) return setState(() => _error = problem);

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final api = ApiService.instance;
      if (sending) {
        await api.forgotPassword(email);
        if (mounted) setState(() => _codeSent = true);
      } else {
        await api.resetPassword(email, _code.text.trim(), _password.text);
        if (mounted) Navigator.pop(context, 'Password updated. Please log in.');
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(TextEditingController c, String label, {bool secret = false}) =>
      TextField(
        controller: c,
        obscureText: secret,
        decoration: InputDecoration(labelText: label),
      );

  @override
  Widget build(BuildContext context) {
    final newPassword = _codeSent;
    return AlertDialog(
      title: Text(widget.forgot ? 'Reset password' : 'Change password'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _email,
              readOnly: !widget.forgot || _codeSent,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            if (_codeSent) ...[
              const Text('If that account exists, a code was emailed to it.'),
              _field(_code, '6-digit code'),
            ],
            if (newPassword) ...[
              _field(_password, 'New password', secret: true),
              _field(_confirm, 'Confirm new password', secret: true),
            ],
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(
            _busy ? 'Please wait…' : (newPassword ? 'Save' : 'Send code'),
          ),
        ),
      ],
    );
  }
}
