import 'package:flutter/material.dart';

import '../data/models.dart';
import '../state/donor_model.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.model});
  final DonorModel model;
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with RestorationMixin {
  final tab = RestorableInt(0);
  static const sections = ['Requests', 'History', 'Profile'];
  static const icons = [
    Icons.water_drop_outlined,
    Icons.history_rounded,
    Icons.person_outline,
  ];
  @override
  String get restorationId => 'donor_home';
  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) =>
      registerForRestoration(tab, 'tab');
  @override
  void dispose() {
    tab.dispose();
    super.dispose();
  }

  void select(int index) => setState(() => tab.value = index);

  @override
  Widget build(BuildContext context) {
    final model = widget.model;
    final data = model.dashboard;
    final wide = MediaQuery.sizeOf(context).width >= 600;
    final body = data == null
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(model.error ?? 'Loading requests…'),
                ),
                FilledButton(
                  onPressed: model.refresh,
                  child: const Text('Retry'),
                ),
                TextButton(
                  onPressed: model.signOut,
                  child: const Text('Sign out'),
                ),
              ],
            ),
          )
        : Column(
            children: [
              if (model.error != null)
                MaterialBanner(
                  content: Text(model.error!),
                  actions: [
                    TextButton(
                      onPressed: model.refresh,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              Expanded(
                child: switch (tab.value) {
                  0 => RequestList(model: model, data: data),
                  1 => ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Text(
                        'Donation history',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 12),
                      if (data.history.isEmpty)
                        const Text(
                          'When staff record a donation, it will appear here.',
                        ),
                      for (final item in data.history)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.check_circle_outline),
                          title: Text(item.hospital),
                          subtitle: Text(item.date),
                        ),
                    ],
                  ),
                  _ => ProfilePage(
                    key: ValueKey(data.donor.id),
                    model: model,
                    donor: data.donor,
                  ),
                },
              ),
            ],
          );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nabd'),
        actions: [
          IconButton(
            tooltip: 'Refresh requests',
            onPressed: model.busy ? null : model.refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Row(
          children: [
            if (wide)
              NavigationRail(
                selectedIndex: tab.value,
                onDestinationSelected: select,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (int i = 0; i < sections.length; i++)
                    NavigationRailDestination(
                      icon: Icon(icons[i]),
                      label: Text(sections[i]),
                    ),
                ],
              ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: body,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: tab.value,
              onDestinationSelected: select,
              destinations: [
                for (int i = 0; i < sections.length; i++)
                  NavigationDestination(
                    icon: Icon(icons[i]),
                    label: sections[i],
                  ),
              ],
            ),
    );
  }
}

class RequestList extends StatelessWidget {
  const RequestList({super.key, required this.model, required this.data});
  final DonorModel model;
  final Dashboard data;
  @override
  Widget build(BuildContext context) {
    final donor = data.donor;
    final requests = model.visibleRequests;
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: model.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        children: [
          Text('Hello, ${donor.name}', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xff742438),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.water_drop_outlined, color: Colors.white),
                const SizedBox(height: 10),
                Text(
                  donor.waitDays == 0
                      ? 'Ready for request alerts'
                      : 'Alerts resume in ${donor.waitDays} days',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${donor.bloodType} donor  ·  ${donor.area}  ·  ${donor.radius} km radius',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Nearby requests', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final (filter, label) in const [
                (RequestFilter.all, 'All'),
                (RequestFilter.urgent, 'Urgent'),
                (RequestFilter.nearby, 'Within 5 km'),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: model.filter == filter,
                  onSelected: (_) => model.setFilter(filter),
                ),
            ],
          ),
          if (requests.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                model.filter == RequestFilter.all
                    ? 'No matching requests right now. You can check your travel radius in Profile.'
                    : 'No requests match this filter.',
              ),
            ),
          for (final r in requests)
            Card(
              margin: const EdgeInsets.only(top: 10),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                leading: CircleAvatar(
                  backgroundColor: const Color(0xfff4dfe4),
                  child: Text(
                    r.bloodType,
                    style: const TextStyle(color: Color(0xff722238)),
                  ),
                ),
                title: Text(r.hospital),
                subtitle: Text(
                  '#${r.id} · ${r.km.toStringAsFixed(1)} km · ${r.free} of ${r.units} units open${r.status == 'new' ? '' : ' · ${r.status}'}',
                ),
                trailing: UrgencyBadge(urgency: r.urgency),
                onTap: () => model.openRequest(r.id),
              ),
            ),
        ],
      ),
    );
  }
}

class UrgencyBadge extends StatelessWidget {
  const UrgencyBadge({super.key, required this.urgency});
  final String urgency;
  @override
  Widget build(BuildContext context) {
    final urgent = urgency == 'Urgent';
    final color = urgent ? const Color(0xffc62828) : const Color(0xff1565c0);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        urgency,
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
