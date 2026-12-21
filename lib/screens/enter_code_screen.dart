import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../widgets/qode_button.dart';

/// The user types a quiz code to join a quiz.
class EnterCodeScreen extends StatefulWidget {
  const EnterCodeScreen({super.key});

  @override
  State<EnterCodeScreen> createState() => _EnterCodeScreenState();
}

class _EnterCodeScreenState extends State<EnterCodeScreen> {
  /// 6 letters or digits.
  static final RegExp _codeFormat = RegExp(r'^[A-Z0-9]{6}$');

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  /// "  dart26 " becomes "DART26" (BR-10).
  String _normalize(String code) => code.trim().toUpperCase();

  /// Returns the error to show below the field, or null when the code is valid.
  String? _validateCode(String? value) {
    final code = _normalize(value ?? '');
    if (code.isEmpty) {
      return 'Saisissez le code du quiz.';
    }
    if (!_codeFormat.hasMatch(code)) {
      return 'Le code contient 6 lettres ou chiffres.';
    }
    return null;
  }

  void _search() {
    // validate() runs _validateCode and shows its error.
    if (!_formKey.currentState!.validate()) {
      return;
    }
    Navigator.of(context).pushNamed(
      AppRoutes.quizFound,
      arguments: _normalize(_codeController.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Rejoindre un quiz')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Entrez le code du quiz', style: textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                'Le code contient 6 caractères, par exemple DART26.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 20),
              // No maxLength here: it would cut a code pasted with spaces.
              TextFormField(
                controller: _codeController,
                validator: _validateCode,
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                textInputAction: TextInputAction.search,
                onFieldSubmitted: (_) => _search(),
                decoration: const InputDecoration(
                  labelText: 'Code du quiz',
                  prefixIcon: Icon(Icons.key_outlined),
                ),
              ),
              const SizedBox(height: 20),
              QodeButton(
                label: 'Rechercher',
                icon: Icons.search,
                onPressed: _search,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
