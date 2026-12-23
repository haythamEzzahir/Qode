import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_form_layout.dart';
import '../widgets/qode_button.dart';

/// Figma frame 6 (register). Field-level errors come from
/// [AuthProvider.register]; success logs the new user in (BR-09).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  Map<AuthField, String> _errors = const {};
  bool _submitting = false;
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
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
    final errors = await context.read<AuthProvider>().register(
      name: _name.text,
      email: _email.text,
      password: _password.text,
      confirmPassword: _confirm.text,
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

  void _openLogin() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed(AppRoutes.login);
    }
  }

  Widget _field({
    required AuthField field,
    required TextEditingController controller,
    required String hint,
    bool password = false,
    TextInputType? keyboardType,
    TextInputAction action = TextInputAction.next,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        key: ValueKey('register-${field.name}'),
        controller: controller,
        enabled: !_submitting,
        obscureText: password && _obscure,
        keyboardType: keyboardType,
        autocorrect: !password && keyboardType != TextInputType.emailAddress,
        textInputAction: action,
        onChanged: (_) => _clearError(field),
        onSubmitted: action == TextInputAction.done ? (_) => _submit() : null,
        decoration: InputDecoration(
          hintText: hint,
          errorText: _errors[field],
          errorMaxLines: 2,
          suffixIcon:
              password
                  ? IconButton(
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
                  )
                  : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthFormLayout(
      onBack: _submitting ? null : _openLogin,
      showBack: true,
      footerText: 'Déjà un compte ?',
      footerAction: 'Se connecter',
      onFooterPressed: _submitting ? null : _openLogin,
      children: [
        Text(
          'Bonjour !\nInscrivez-vous pour commencer',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 32),
        _field(field: AuthField.name, controller: _name, hint: 'Nom'),
        _field(
          field: AuthField.email,
          controller: _email,
          hint: 'Entrez votre email',
          keyboardType: TextInputType.emailAddress,
        ),
        _field(
          field: AuthField.password,
          controller: _password,
          hint: 'Mot de passe',
          password: true,
        ),
        _field(
          field: AuthField.confirmPassword,
          controller: _confirm,
          hint: 'Confirmez le mot de passe',
          password: true,
          action: TextInputAction.done,
        ),
        const SizedBox(height: 20),
        if (_submitting)
          const Center(child: CircularProgressIndicator())
        else
          QodeButton(label: 'S’inscrire', onPressed: _submit),
      ],
    );
  }
}
