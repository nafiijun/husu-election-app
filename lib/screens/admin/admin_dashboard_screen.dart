import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/election_provider.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ElectionProvider>().loadElections(adminView: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<ElectionProvider>();

    final total = provider.elections.length;
    final active = provider.elections.where((e) => e.isActive).length;
    final published = provider.elections.where((e) => e.isPublished).length;
    final draft = provider.elections.where((e) => e.isDraft).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.pushNamed(context, '/profile'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            provider.loadElections(adminView: true),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Admin greeting
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: Color(0xFFe8a020),
                      child: Icon(Icons.admin_panel_settings,
                          color: Color(0xFF0a1628), size: 24),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Admin Panel',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium!
                                .copyWith(fontSize: 17)),
                        Text(
                          auth.appUser?.name ?? 'Administrator',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Stats row
            Text('Overview',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.6,
              children: [
                _StatCard(
                    label: 'Total Elections',
                    value: '$total',
                    icon: Icons.ballot_outlined,
                    color: const Color(0xFF1a3a6b)),
                _StatCard(
                    label: 'Active',
                    value: '$active',
                    icon: Icons.play_circle_outline,
                    color: const Color(0xFF22c55e)),
                _StatCard(
                    label: 'Published',
                    value: '$published',
                    icon: Icons.emoji_events_outlined,
                    color: const Color(0xFFe8a020)),
                _StatCard(
                    label: 'Draft',
                    value: '$draft',
                    icon: Icons.edit_outlined,
                    color: Colors.blueGrey),
              ],
            ),
            const SizedBox(height: 24),

            // Quick actions
            Text('Quick Actions',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            _ActionTile(
              icon: Icons.add_circle_outline,
              title: 'Manage Elections',
              subtitle: 'Create, edit and control elections',
              color: const Color(0xFF22c55e),
              onTap: () => Navigator.pushNamed(
                  context, '/admin/elections'),
            ),
            const SizedBox(height: 10),
            _ActionTile(
              icon: Icons.list_alt_outlined,
              title: 'Manage Positions',
              subtitle: 'Add positions to elections',
              color: const Color(0xFFe8a020),
              onTap: () => Navigator.pushNamed(
                  context, '/admin/positions'),
            ),
            const SizedBox(height: 10),
            _ActionTile(
              icon: Icons.people_outline,
              title: 'Manage Candidates',
              subtitle: 'Add and edit candidates',
              color: Colors.blueAccent,
              onTap: () => Navigator.pushNamed(
                  context, '/admin/candidates'),
            ),
            const SizedBox(height: 10),
            _ActionTile(
              icon: Icons.bar_chart_outlined,
              title: 'Statistics',
              subtitle: 'View voting statistics',
              color: Colors.purpleAccent,
              onTap: () => Navigator.pushNamed(
                  context, '/admin/statistics'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 22),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: color)),
                Text(label,
                    style: const TextStyle(
                        fontSize: 11, color: Colors.white54)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                    Text(subtitle,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.white54)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white38),
            ],
          ),
        ),
      ),
    );
  }
}
