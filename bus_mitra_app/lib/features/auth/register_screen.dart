import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/app_router.dart';
import 'auth_form.dart';
import 'auth_provider.dart';

/// Creates passenger accounts. Drivers are added by an admin.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _register() {
    final phone = _phone.text.trim();
    return context.read<AuthProvider>().register(
      fullName: _fullName.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
      phone: phone.isEmpty ? null : phone,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthForm(
      title: 'Create an account',
      submitLabel: 'Register',
      onSubmit: _register,
      switchLabel: 'Already have an account? Log in',
      onSwitch: () => context.go(AppRoutes.login),
      fields: [
        TextFormField(
          controller: _fullName,
          decoration: const InputDecoration(labelText: 'Full name'),
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          validator: requiredField('Enter your full name'),
        ),
        TextFormField(
          controller: _email,
          decoration: const InputDecoration(labelText: 'Email'),
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          validator: validateEmail,
        ),
        TextFormField(
          controller: _phone,
          decoration: const InputDecoration(labelText: 'Phone (optional)'),
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
        ),
        TextFormField(
          controller: _password,
          decoration: const InputDecoration(labelText: 'Password'),
          obscureText: true,
          validator: validateNewPassword,
        ),
      ],
    );
  }
}
