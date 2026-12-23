import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_form_layout.dart';
import '../widgets/qode_button.dart';

/// Figma frame 5 (login). Errors come from [AuthProvider.login]; a wrong
/// email or password shows one generic message (BR-09).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  Map<AuthField, String> _errors = const {};
  bool _submitting = false;
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _errors = const {};
    });
    final errors = await context.read<AuthProvider>().login(
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) {
      return;
    }
    if (errors.isEmpty) {
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
      return;
    }
    setState(() {
      _submitting = false;
      _errors = errors;
    });
  }

  void _clearError(AuthField field) {
    if (_errors.containsKey(field)) {
      setState(() => _errors = Map.of(_errors)..remove(field));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthFormLayout(
      footerText: 'Pas encore de compte ?',
      footerAction: 'Créer un compte',
      onFooterPressed:
          _submitting
              ? null
              : () => Navigator.of(context).pushNamed(AppRoutes.register),
      children: [
        Text(
          'Bon retour !\nRavi de vous revoir.',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 32),
        TextField(
          key: const ValueKey('login-email'),
          controller: _email,
          enabled: !_submitting,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          textInputAction: TextInputAction.next,
          onChanged: (_) => _clearError(AuthField.email),
          decoration: InputDecoration(
            hintText: 'Entrez votre email',
            errorText: _errors[AuthField.email],
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('login-password'),
          controller: _password,
          enabled: !_submitting,
          obscureText: _obscure,
          textInputAction: TextInputAction.done,
          onChanged: (_) => _clearError(AuthField.password),
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            hintText: 'Entrez votre mot de passe',
            errorText: _errors[AuthField.password],
            suffixIcon: IconButton(
              tooltip:
                  _obscure
                      ? 'Afficher le mot de passe'
                      : 'Masquer le mot de passe',
              icon: Icon(
                _obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
        ),
        const SizedBox(height: 32),
        if (_submitting)
          const Center(child: CircularProgressIndicator())
        else
          QodeButton(label: 'Se connecter', onPressed: _submit),
      ],
    );
  }
}
