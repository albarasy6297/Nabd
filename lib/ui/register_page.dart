import 'package:flutter/material.dart';

import '../data/models.dart';
import '../state/donor_model.dart';
import 'sign_in_page.dart' show menuItems;

/// Screen 3: creates a donor account with blood group and area.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, required this.model});
  final DonorModel model;
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(),
      email = TextEditingController(),
      password = TextEditingController(),
      confirm = TextEditingController();
  bool hidden = true;
  String? blood;
  String area = areas.first;
  DateTime? lastDate;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    await widget.model.register({
      'name': name.text.trim(),
      'email': email.text.trim(),
      'password': password.text,
      'blood_type': blood,
      'area': area,
      'last_donated_on': lastDate?.toIso8601String().substring(0, 10),
    });
  }

  Future<void> pickDate() async {
    final today = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: lastDate ?? today,
      firstDate: DateTime(1900),
      lastDate: today,
    );
    if (date != null && mounted) setState(() => lastDate = date);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.model,
    builder: (context, _) {
      final model = widget.model;
      final theme = Theme.of(context);
      return Scaffold(
        appBar: AppBar(title: const Text('Create account')),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Form(
                  key: form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 14,
                    children: [
                      Text(
                        'Join the Nabd donor network',
                        style: theme.textTheme.headlineMedium,
                      ),
                      const Text(
                        'Use fictional details for this classroom project.',
                      ),
                      TextFormField(
                        controller: name,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Full name',
                        ),
                        validator: (s) =>
                            (s ?? '').trim().isEmpty ? 'Enter a name.' : null,
                      ),
                      TextFormField(
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email'),
                        validator: (s) => (s ?? '').contains('@')
                            ? null
                            : 'Enter an email address.',
                      ),
                      TextFormField(
                        controller: password,
                        obscureText: hidden,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          suffixIcon: IconButton(
                            tooltip: hidden ? 'Show password' : 'Hide password',
                            icon: Icon(
                              hidden ? Icons.visibility : Icons.visibility_off,
                            ),
                            onPressed: () => setState(() => hidden = !hidden),
                          ),
                        ),
                        validator: (s) => (s ?? '').length >= 8
                            ? null
                            : 'Use at least 8 characters.',
                      ),
                      TextFormField(
                        controller: confirm,
                        obscureText: hidden,
                        decoration: const InputDecoration(
                          labelText: 'Confirm password',
                        ),
                        validator: (s) => s == password.text
                            ? null
                            : 'The passwords do not match.',
                      ),
                      DropdownButtonFormField<String>(
                        initialValue: blood,
                        decoration: const InputDecoration(
                          labelText: 'Blood group',
                        ),
                        items: menuItems(bloodTypes),
                        onChanged: (v) => setState(() => blood = v),
                        validator: (s) =>
                            s == null ? 'Select a blood group.' : null,
                      ),
                      DropdownButtonFormField<String>(
                        initialValue: area,
                        decoration: const InputDecoration(
                          labelText: 'Approximate area',
                        ),
                        items: menuItems(areas),
                        onChanged: (v) => setState(() => area = v!),
                      ),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.calendar_today_outlined),
                        label: Text(
                          lastDate == null
                              ? 'Last donation date (optional)'
                              : 'Last donation: ${lastDate!.toIso8601String().substring(0, 10)}',
                        ),
                        onPressed: pickDate,
                      ),
                      if (model.error != null)
                        Text(
                          model.error!,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      FilledButton(
                        onPressed: model.busy ? null : submit,
                        child: model.busy
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Create account and start'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
