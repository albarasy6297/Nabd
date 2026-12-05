import 'package:flutter/material.dart';

import '../data/models.dart';
import '../state/donor_model.dart';

/// Screen 7: pending pledges and completed donations, in two tabs.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.model, required this.data});
  final DonorModel model;
  final Dashboard data;

  Future<void> withdraw(BuildContext context, BloodRequest r) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel this pledge?'),
        content: Text(
          '${r.hospital} will be told you can no longer come for request #${r.id}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep pledge'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel pledge'),
          ),
        ],
      ),
    );
    if (sure == true) await model.respond(r.id, 'declined');
  }

  @override
  Widget build(BuildContext context) {
    final pledges = model.pledges;
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: 'Pending (${pledges.length})'),
              Tab(text: 'Past donations (${data.history.length})'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                pledges.isEmpty
                    ? const _Empty(
                        icon: Icons.volunteer_activism_outlined,
                        text: 'No pending pledges. Accept a request to see it here.',
                      )
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          for (final r in pledges)
                            Card(
                              child: ListTile(
                                leading: CircleAvatar(child: Text(r.bloodType)),
                                title: Text(r.hospital),
                                subtitle: Text('#REQ-${r.id} · ${r.urgency}'),
                                onTap: () => model.openRequest(r.id),
                                trailing: TextButton(
                                  onPressed: model.busy
                                      ? null
                                      : () => withdraw(context, r),
                                  child: const Text('Cancel'),
                                ),
                              ),
                            ),
                        ],
                      ),
                data.history.isEmpty
                    ? const _Empty(
                        icon: Icons.history_rounded,
                        text: 'When staff record a donation, it will appear here.',
                      )
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          for (final item in data.history)
                            Card(
                              child: ListTile(
                                leading: const Icon(
                                  Icons.check_circle,
                                  color: Color(0xff2e7d32),
                                ),
                                title: Text(item.hospital),
                                subtitle: Text(item.date),
                                trailing: const Chip(label: Text('Donated')),
                              ),
                            ),
                        ],
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
