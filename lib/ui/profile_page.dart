import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models.dart';
import '../state/donor_model.dart';
import 'sign_in_page.dart' show menuItems;

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.model, required this.donor});
  final DonorModel model;
  final Donor donor;
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final form = GlobalKey<FormState>();
  final prefs = SharedPreferencesAsync();
  late final radius = TextEditingController(
    text: widget.donor.radius.toString(),
  );
  late final phone = TextEditingController(text: widget.donor.phone);
  late String blood = widget.donor.bloodType, area = widget.donor.area;
  bool edited = false;
  Future<void> writes = Future.value();
  String get draftKey => 'radius-draft-${widget.donor.id}';

  @override
  void initState() {
    super.initState();
    unawaited(restoreDraft());
  }

  Future<void> restoreDraft() async {
    final draft = await prefs.getString(draftKey);
    if (mounted && !edited && draft != null) radius.text = draft;
  }

  void saveDraft(String value) {
    edited = true;
    final key = draftKey;
    writes = writes.then((_) => prefs.setString(key, value));
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    final ok = await widget.model.saveProfile({
      'blood_type': blood,
      'area': area,
      'radius_km': int.parse(radius.text),
      'phone': phone.text.trim(),
    });
    if (ok && mounted) {
      await writes;
      if (mounted) await prefs.remove(draftKey);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile saved. Your matches are updated.'),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    radius.dispose();
    phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disabled = widget.model.busy;
    return Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Donor profile',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(widget.donor.name),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            initialValue: blood,
            decoration: const InputDecoration(labelText: 'Blood group'),
            items: menuItems(bloodTypes),
            onChanged: disabled ? null : (v) => setState(() => blood = v!),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: area,
            decoration: const InputDecoration(labelText: 'Approximate area'),
            items: menuItems(areas),
            onChanged: disabled ? null : (v) => setState(() => area = v!),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: radius,
            enabled: !disabled,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Travel radius (km)',
              helperText: 'Your radius draft is saved as you type.',
            ),
            validator: (s) => DonorModel.radiusError(s ?? ''),
            onChanged: saveDraft,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: phone,
            enabled: !disabled,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Demo phone (optional)',
              helperText: 'Visible to hospital staff after you accept.',
            ),
            validator: (s) =>
                s == null ||
                    s.isEmpty ||
                    RegExp(r'^[+0-9 ()-]{6,25}$').hasMatch(s)
                ? null
                : 'Enter 6–25 phone characters.',
          ),
          const SizedBox(height: 16),
          Text(
            'Last donation: ${widget.donor.lastDonation ?? 'No date recorded'}',
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: disabled ? null : save,
            child: const Text('Save profile'),
          ),
          TextButton(
            onPressed: disabled ? null : widget.model.signOut,
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}
