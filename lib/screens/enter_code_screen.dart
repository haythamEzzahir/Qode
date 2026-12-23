import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../widgets/qode_app_bar.dart';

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
    return Scaffold(
      appBar: QodeAppBar(title: const Text('Rejoindre un quiz')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppShadows.hairline),
                  boxShadow: AppShadows.card,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Entrez le code du quiz',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Le code contient 6 lettres ou chiffres',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 14),
                    // No maxLength here: it would cut a code pasted with
                    // spaces.
                    TextFormField(
                      controller: _codeController,
                      validator: _validateCode,
                      textCapitalization: TextCapitalization.characters,
                      autocorrect: false,
                      textInputAction: TextInputAction.search,
                      onFieldSubmitted: (_) => _search(),
                      decoration: const InputDecoration(
                        hintText: 'Ex. : DART26',
                      ),
                    ),
                    const SizedBox(height: 18),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: _search,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.search),
                        label: const Text('Rechercher'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
