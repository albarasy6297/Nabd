import 'package:flutter/material.dart';

import '../state/donor_model.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key, required this.model});
  final DonorModel model;
  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController(), password = TextEditingController();
  bool hidden = true;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    await widget.model.authenticate({
      'email': email.text.trim(),
      'password': password.text,
    }, register: false);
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
                      'Welcome back',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const Text(
                      'Sign in to see nearby blood requests and let hospital staff know if you can come.',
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
                      validator: (s) =>
                          (s ?? '').isEmpty ? 'Enter your password.' : null,
                    ),
                    if (model.error != null)
                      Text(
                        model.error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    FilledButton(
                      onPressed: model.busy ? null : submit,
                      child: const Text('Sign in'),
                    ),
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
                      onPressed: model.busy ? null : model.openRegister,
                      child: const Text('No account yet? Create one'),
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
