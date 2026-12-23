import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../widgets/qode_app_bar.dart';
import '../widgets/qode_button.dart';

/// Changes the name and email of the current user. Field errors come from
/// [AuthProvider.updateProfile].
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  Map<AuthField, String> _errors = const {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _name = TextEditingController(text: user?.name);
    _email = TextEditingController(text: user?.email);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _errors = const {};
    });
    final errors = await context.read<AuthProvider>().updateProfile(
      name: _name.text,
      email: _email.text,
    );
    if (!mounted) {
      return;
    }
    if (errors.isNotEmpty) {
      setState(() {
        _saving = false;
        _errors = errors;
      });
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Profil mis à jour.')));
    Navigator.of(context).pop();
  }

  Widget _field({
    required AuthField field,
    required String label,
    required TextEditingController controller,
    required TextInputType keyboardType,
    required TextInputAction action,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(label, style: Theme.of(context).textTheme.titleMedium),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: label,
          child: TextField(
            key: ValueKey('profile-${field.name}'),
            controller: controller,
            enabled: !_saving,
            keyboardType: keyboardType,
            autocorrect: false,
            textInputAction: action,
            onChanged: (_) {
              if (_errors.containsKey(field)) {
                setState(() => _errors = Map.of(_errors)..remove(field));
              }
            },
            onSubmitted: action == TextInputAction.done ? (_) => _save() : null,
            decoration: InputDecoration(
              errorText: _errors[field],
              errorMaxLines: 2,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: QodeAppBar(title: const Text('Modifier le profil')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            _field(
              field: AuthField.name,
              label: 'Nom',
              controller: _name,
              keyboardType: TextInputType.name,
              action: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            _field(
              field: AuthField.email,
              label: 'Email',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              action: TextInputAction.done,
            ),
            const SizedBox(height: 28),
            if (_saving)
              const Center(child: CircularProgressIndicator())
            else
              QodeButton(label: 'Enregistrer', onPressed: _save),
          ],
        ),
      ),
    );
  }
}
