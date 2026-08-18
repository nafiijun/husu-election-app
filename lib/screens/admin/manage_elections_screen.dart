import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/election_provider.dart';
import '../../models/election.dart';
import '../../widgets/status_badge.dart';

class ManageElectionsScreen extends StatefulWidget {
  const ManageElectionsScreen({super.key});

  @override
  State<ManageElectionsScreen> createState() => _ManageElectionsScreenState();
}

class _ManageElectionsScreenState extends State<ManageElectionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ElectionProvider>().loadElections(adminView: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ElectionProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Elections')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateDialog(context),
        backgroundColor: const Color(0xFFe8a020),
        foregroundColor: const Color(0xFF0a1628),
        icon: const Icon(Icons.add),
        label: const Text('New Election'),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.elections.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.ballot_outlined,
                          size: 64, color: Colors.white.withOpacity(0.2)),
                      const SizedBox(height: 16),
                      const Text('No elections yet.',
                          style: TextStyle(color: Colors.white54)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () =>
                      provider.loadElections(adminView: true),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.elections.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      return _ElectionTile(
                          election: provider.elections[i]);
                    },
                  ),
                ),
    );
  }

  void _showCreateDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    DateTime? startDate;
    DateTime? endDate;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('Create Election'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Title *'),
                    validator: (v) => v == null || v.isEmpty
                        ? 'Required'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Description'),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today,
                        color: Color(0xFFe8a020)),
                    title: Text(
                      startDate == null
                          ? 'Set Start Date *'
                          : 'Start: ${_fmt(startDate!)}',
                      style: const TextStyle(
                          fontSize: 14, color: Colors.white70),
                    ),
                    onTap: () async {
                      final d = await showDatePicker(
                        context: ctx,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now()
                            .add(const Duration(days: 365)),
                      );
                      if (d != null) setDlgState(() => startDate = d);
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_available,
                        color: Color(0xFFe8a020)),
                    title: Text(
                      endDate == null
                          ? 'Set End Date (optional)'
                          : 'End: ${_fmt(endDate!)}',
                      style: const TextStyle(
                          fontSize: 14, color: Colors.white70),
                    ),
                    onTap: () async {
                      final d = await showDatePicker(
                        context: ctx,
                        initialDate: startDate ?? DateTime.now(),
                        firstDate: startDate ?? DateTime.now(),
                        lastDate: DateTime.now()
                            .add(const Duration(days: 365)),
                      );
                      if (d != null) setDlgState(() => endDate = d);
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                if (startDate == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Please set a start date')),
                  );
                  return;
                }
                Navigator.pop(ctx);
                final provider = context.read<ElectionProvider>();
                await provider.createElection(
                  title: titleCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  startDate: startDate!,
                  endDate: endDate,
                );
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';
}

class _ElectionTile extends StatelessWidget {
  final Election election;
  const _ElectionTile({required this.election});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(election.title,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ),
                StatusBadge(status: election.status),
              ],
            ),
            if (election.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(election.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12, color: Colors.white54)),
            ],
            const SizedBox(height: 12),
            // Action buttons
            Wrap(
              spacing: 8,
              children: [
                if (election.isDraft)
                  _ActionBtn(
                    label: 'Start',
                    icon: Icons.play_arrow,
                    color: const Color(0xFF22c55e),
                    onTap: () => _updateStatus(context, 'active'),
                  ),
                if (election.isActive)
                  _ActionBtn(
                    label: 'Close',
                    icon: Icons.stop,
                    color: Colors.orangeAccent,
                    onTap: () => _updateStatus(context, 'closed'),
                  ),
                if (election.isClosed)
                  _ActionBtn(
                    label: 'Publish',
                    icon: Icons.publish,
                    color: const Color(0xFFe8a020),
                    onTap: () => _updateStatus(context, 'published'),
                  ),
                _ActionBtn(
                  label: 'Results',
                  icon: Icons.bar_chart,
                  color: Colors.blueAccent,
                  onTap: () => Navigator.pushNamed(
                      context, '/results',
                      arguments: election.id),
                ),
                _ActionBtn(
                  label: 'Delete',
                  icon: Icons.delete_outline,
                  color: Colors.redAccent,
                  onTap: () => _confirmDelete(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _updateStatus(BuildContext context, String status) async {
    final provider = context.read<ElectionProvider>();
    await provider.updateElectionStatus(election.id, status);
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Election'),
        content: Text(
            'Delete "${election.title}"? This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await context
                  .read<ElectionProvider>()
                  .deleteElection(election.id);
            },
            child: const Text('Delete',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
