import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/models.dart';
import '../state/donor_model.dart';

class RequestPage extends StatelessWidget {
  const RequestPage({super.key, required this.model, required this.id});
  final DonorModel model;
  final int id;

  Future<void> directions(BuildContext context, BloodRequest r) async {
    final point = r.point!;
    final url = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '${point[0]},${point[1]}',
    });
    try {
      if (await launchUrl(url, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // The address stays visible when no maps application is available.
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not open maps. The demo address is shown above.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final r = model.dashboard?.requests
          .where((item) => item.id == id)
          .firstOrNull;
      final theme = Theme.of(context);
      final body = model.starting
          ? const Center(child: CircularProgressIndicator())
          : r == null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    model.error ?? 'This request is no longer on your list.',
                  ),
                  TextButton(
                    onPressed: model.navigation.back,
                    child: const Text('Back to requests'),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(22),
              children: [
                Text(r.hospital, style: theme.textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text('Request #${r.id} · ${r.urgency}'),
                const Divider(height: 32),
                Text(
                  '${r.bloodType} red cells',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  '${r.units} ${r.units == 1 ? 'unit' : 'units'} requested · ${r.free} open',
                ),
                Text('${r.km.toStringAsFixed(1)} km from your selected area'),
                const SizedBox(height: 24),
                if (model.error != null)
                  Text(
                    model.error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                if (r.status == 'accepted') ...[
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      'You accepted this request.',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(r.address!),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => directions(context, r),
                    icon: const Icon(Icons.directions_outlined),
                    label: const Text('Open demo location'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => model.navigation.openConfirmation(id),
                    icon: const Icon(Icons.receipt_long_outlined),
                    label: const Text('Show confirmation'),
                  ),
                  TextButton(
                    onPressed: model.busy
                        ? null
                        : () => model.respond(id, 'declined'),
                    child: const Text('Withdraw response'),
                  ),
                ] else ...[
                  if (r.status == 'declined')
                    const Text('You declined this request.'),
                  FilledButton(
                    onPressed: model.busy || r.free == 0
                        ? null
                        : () => model.accept(id),
                    child: const Text('Accept request'),
                  ),
                  if (r.status != 'declined')
                    OutlinedButton(
                      onPressed: model.busy
                          ? null
                          : () => model.respond(id, 'declined'),
                      child: const Text('Decline'),
                    ),
                ],
              ],
            );
      return Scaffold(
        appBar: AppBar(
          title: const Text('Request details'),
          leading: BackButton(onPressed: model.navigation.back),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: body,
            ),
          ),
        ),
      );
    },
  );
}
