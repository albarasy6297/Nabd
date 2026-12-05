import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/models.dart';
import '../state/donor_model.dart';

/// Screen 6: shown after the donor accepts a request.
class ConfirmationPage extends StatelessWidget {
  const ConfirmationPage({super.key, required this.model, required this.id});
  final DonorModel model;
  final int id;

  Future<void> open(BuildContext context, Uri url, String fallback) async {
    try {
      if (await launchUrl(url, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Fall through to the message below.
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(fallback)));
    }
  }

  Uri mapsUrl(BloodRequest r) {
    final p = r.point;
    return Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': p == null ? r.hospital : '${p[0]},${p[1]}',
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final theme = Theme.of(context);
      final r = model.dashboard?.requests
          .where((item) => item.id == id)
          .firstOrNull;
      return Scaffold(
        appBar: AppBar(title: const Text('Donation confirmed')),
        body: SafeArea(
          child: r == null
              ? const Center(child: Text('This request is no longer listed.'))
              : ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 96,
                      color: Color(0xff2e7d32),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Thank you, your pledge is recorded!',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Please bring your ID and mention your Nabd request number at reception.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.tag),
                            title: Text('#REQ-${r.id}'),
                            subtitle: const Text('Request number'),
                          ),
                          ListTile(
                            leading: const Icon(Icons.local_hospital_outlined),
                            title: Text(r.hospital),
                            subtitle: Text(r.address ?? 'Blood bank'),
                          ),
                          ListTile(
                            leading: const Icon(Icons.bloodtype_outlined),
                            title: Text('${r.bloodType} · ${r.urgency}'),
                            subtitle: const Text('Blood group and urgency'),
                          ),
                          if (r.phone != null)
                            ListTile(
                              leading: const Icon(Icons.phone_outlined),
                              title: Text(r.phone!),
                              subtitle: const Text('Blood bank coordinator'),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => open(
                        context,
                        mapsUrl(r),
                        'Could not open maps. The address is shown above.',
                      ),
                      icon: const Icon(Icons.directions_outlined),
                      label: const Text('Get directions'),
                    ),
                    if (r.phone != null) ...[
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () => open(
                          context,
                          Uri(scheme: 'tel', path: r.phone),
                          'Could not open the phone dialer.',
                        ),
                        icon: const Icon(Icons.call_outlined),
                        label: const Text('Call the blood bank'),
                      ),
                    ],
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: model.navigation.home,
                      child: const Text('Back to home'),
                    ),
                  ],
                ),
        ),
      );
    },
  );
}
