import 'package:flutter/material.dart';

import '../data/models.dart';
import '../state/donor_model.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key, required this.model});
  final DonorModel model;
  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(),
      email = TextEditingController(),
      password = TextEditingController();
  bool register = false;
  String? blood;
  String area = areas.first;
  DateTime? lastDate;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    await widget.model.authenticate({
      'email': email.text.trim(),
      'password': password.text,
      if (register) ...{
        'name': name.text.trim(),
        'blood_type': blood,
        'area': area,
        'last_donated_on': lastDate?.toIso8601String().substring(0, 10),
      },
    }, register: register);
  }

  @override
  Widget build(BuildContext context) {
    final model = widget.model;
    return Scaffold(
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
                    Row(
                      children: [
                        Icon(
                          Icons.water_drop_rounded,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Nabd',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                    Text(
                      register ? 'Create donor profile' : 'Donor sign in',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    Text(
                      register
                          ? 'Use fictional details for this classroom project.'
                          : 'See nearby blood requests and let hospital staff know if you can come.',
                    ),
                    if (register)
                      TextFormField(
                        controller: name,
                        decoration: const InputDecoration(labelText: 'Name'),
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
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Password'),
                      validator: (s) => (s ?? '').length >= (register ? 8 : 1)
                          ? null
                          : register
                          ? 'Use at least 8 characters.'
                          : 'Enter your password.',
                    ),
                    if (register) ...[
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
                              : lastDate!.toIso8601String().substring(0, 10),
                        ),
                        onPressed: () async {
                          final today = DateTime.now();
                          final date = await showDatePicker(
                            context: context,
                            initialDate: lastDate ?? today,
                            firstDate: DateTime(1900),
                            lastDate: today,
                          );
                          if (date != null && mounted) {
                            setState(() => lastDate = date);
                          }
                        },
                      ),
                    ],
                    if (model.error != null)
                      Text(
                        model.error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    FilledButton(
                      onPressed: model.busy ? null : submit,
                      child: Text(register ? 'Create account' : 'Sign in'),
                    ),
                    if (!register)
                      OutlinedButton(
                        onPressed: model.busy
                            ? null
                            : () => model.authenticate({
                                'email': 'sara@example.test',
                                'password': 'Nabd-demo-26',
                              }),
                        child: const Text('Try Sara’s demo'),
                      ),
                    TextButton(
                      onPressed: model.busy
                          ? null
                          : () => setState(() {
                              register = !register;
                              form.currentState?.reset();
                            }),
                      child: Text(
                        register ? 'Back to sign in' : 'Create a donor account',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

List<DropdownMenuItem<String>> menuItems(List<String> values) =>
    values.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList();
