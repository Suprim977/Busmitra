import 'package:flutter/material.dart';

import '../../core/api_client.dart';

// These rules match the backend's auth.validation.ts.

String? validateEmail(String? value) {
  final isValid = RegExp(
    r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
  ).hasMatch((value ?? '').trim());
  return isValid ? null : 'Enter a valid email';
}

String? validateNewPassword(String? value) =>
    (value ?? '').length < 8 ? 'Use at least 8 characters' : null;

String? Function(String?) requiredField(String message) =>
    (value) => (value ?? '').trim().isEmpty ? message : null;

/// The layout and submit handling shared by the login and register screens.
class AuthForm extends StatefulWidget {
  const AuthForm({
    super.key,
    required this.title,
    required this.fields,
    required this.submitLabel,
    required this.onSubmit,
    required this.switchLabel,
    required this.onSwitch,
  });

  final String title;
  final List<Widget> fields;
  final String submitLabel;
  final Future<void> Function() onSubmit;
  final String switchLabel;
  final VoidCallback onSwitch;

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;
  String? _error;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    String? error;
    try {
      await widget.onSubmit();
    } on ApiException catch (e) {
      error = e.message;
    } catch (e) {
      debugPrint('Form submit failed: $e');
      error = 'Something went wrong. Please try again.';
    }

    // On success the router has usually replaced this screen already.
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.directions_bus,
                    size: 56,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  for (final field in widget.fields) ...[
                    field,
                    const SizedBox(height: 16),
                  ],
                  if (_error case final error?) ...[
                    Text(
                      error,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                    const SizedBox(height: 16),
                  ],
                  FilledButton(
                    onPressed: _isSubmitting ? null : _submit,
                    child: Text(
                      _isSubmitting ? 'Please wait...' : widget.submitLabel,
                    ),
                  ),
                  TextButton(
                    onPressed: _isSubmitting ? null : widget.onSwitch,
                    child: Text(widget.switchLabel),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
