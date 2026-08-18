import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/election_provider.dart';
import '../../models/election.dart';
import '../../models/position.dart';
import '../../models/candidate.dart';

class ManageCandidatesScreen extends StatefulWidget {
  const ManageCandidatesScreen({super.key});

  @override
  State<ManageCandidatesScreen> createState() =>
      _ManageCandidatesScreenState();
}

class _ManageCandidatesScreenState extends State<ManageCandidatesScreen> {
  Election? _selectedElection;
  Position? _selectedPosition;
  List<Position> _positions = [];
  List<Candidate> _candidates = [];
  bool _loadingPositions = false;
  bool _loadingCandidates = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ElectionProvider>().loadElections(adminView: true);
    });
  }

  Future<void> _loadPositions(String electionId) async {
    setState(() {
      _loadingPositions = true;
      _selectedPosition = null;
      _candidates = [];
    });
    final positions = await context
        .read<ElectionProvider>()
        .getPositions(electionId);
    setState(() {
      _positions = positions;
      _loadingPositions = false;
    });
  }

  Future<void> _loadCandidates(String positionId) async {
    setState(() => _loadingCandidates = true);
    final candidates = await context
        .read<ElectionProvider>()
        .getCandidates(positionId);
    setState(() {
      _candidates = candidates;
      _loadingCandidates = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ElectionProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Candidates')),
      floatingActionButton: _selectedPosition != null
          ? FloatingActionButton.extended(
              onPressed: () => _showAddDialog(context),
              backgroundColor: const Color(0xFFe8a020),
              foregroundColor: const Color(0xFF0a1628),
              icon: const Icon(Icons.person_add),
              label: const Text('Add Candidate'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              children: [
                // Election dropdown
                DropdownButtonFormField<Election>(
                  value: _selectedElection,
                  decoration: const InputDecoration(
                    labelText: 'Select Election',
                    prefixIcon: Icon(Icons.ballot_outlined,
                        color: Color(0xFFe8a020)),
                  ),
                  dropdownColor: const Color(0xFF0f2040),
                  items: provider.elections
                      .map((e) => DropdownMenuItem(
                          value: e, child: Text(e.title)))
                      .toList(),
                  onChanged: (e) {
                    setState(() => _selectedElection = e);
                    if (e != null) _loadPositions(e.id);
                  },
                ),
                const SizedBox(height: 12),

                // Position dropdown
                if (!_loadingPositions && _positions.isNotEmpty)
                  DropdownButtonFormField<Position>(
                    value: _selectedPosition,
                    decoration: const InputDecoration(
                      labelText: 'Select Position',
                      prefixIcon: Icon(Icons.list_alt_outlined,
                          color: Color(0xFFe8a020)),
                    ),
                    dropdownColor: const Color(0xFF0f2040),
                    items: _positions
                        .map((p) => DropdownMenuItem(
                            value: p, child: Text(p.title)))
                        .toList(),
                    onChanged: (p) {
                      setState(() => _selectedPosition = p);
                      if (p != null) _loadCandidates(p.id);
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Expanded(
            child: _selectedPosition == null
                ? const Center(
                    child: Text(
                        'Select an election and position.',
                        style: TextStyle(color: Colors.white38)))
                : _loadingCandidates
                    ? const Center(child: CircularProgressIndicator())
                    : _candidates.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                Icon(Icons.people_outline,
                                    size: 56,
                                    color:
                                        Colors.white.withOpacity(0.2)),
                                const SizedBox(height: 12),
                                const Text('No candidates yet.',
                                    style: TextStyle(
                                        color: Colors.white38)),
                              ],
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16),
                            itemCount: _candidates.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, i) =>
                                _CandidateTile(
                              candidate: _candidates[i],
                              onDelete: () async {
                                await context
                                    .read<ElectionProvider>()
                                    .deleteCandidate(_candidates[i].id);
                                _loadCandidates(_selectedPosition!.id);
                              },
                              onEdit: () => _showEditDialog(
                                  context, _candidates[i]),
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final deptCtrl = TextEditingController();
    final manifestoCtrl = TextEditingController();
    final photoCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Candidate'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Full Name *'),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: deptCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Department *'),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: manifestoCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Manifesto'),
                  maxLines: 4,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: photoCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Photo URL (optional)'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(ctx);
              await context.read<ElectionProvider>().createCandidate(
                    positionId: _selectedPosition!.id,
                    name: nameCtrl.text.trim(),
                    department: deptCtrl.text.trim(),
                    manifesto: manifestoCtrl.text.trim().isEmpty
                        ? null
                        : manifestoCtrl.text.trim(),
                    photoUrl: photoCtrl.text.trim().isEmpty
                        ? null
                        : photoCtrl.text.trim(),
                  );
              _loadCandidates(_selectedPosition!.id);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, Candidate c) {
    final nameCtrl = TextEditingController(text: c.name);
    final deptCtrl = TextEditingController(text: c.department);
    final manifestoCtrl =
        TextEditingController(text: c.manifesto ?? '');
    final photoCtrl =
        TextEditingController(text: c.photoUrl ?? '');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Candidate'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Full Name *'),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: deptCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Department *'),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: manifestoCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Manifesto'),
                  maxLines: 4,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: photoCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Photo URL (optional)'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(ctx);
              await context
                  .read<ElectionProvider>()
                  .updateCandidate(c.id, {
                'name': nameCtrl.text.trim(),
                'department': deptCtrl.text.trim(),
                'manifesto': manifestoCtrl.text.trim().isEmpty
                    ? null
                    : manifestoCtrl.text.trim(),
                'photoUrl': photoCtrl.text.trim().isEmpty
                    ? null
                    : photoCtrl.text.trim(),
              });
              _loadCandidates(_selectedPosition!.id);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _CandidateTile extends StatelessWidget {
  final Candidate candidate;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const _CandidateTile({
    required this.candidate,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFe8a020),
          backgroundImage: candidate.photoUrl != null
              ? NetworkImage(candidate.photoUrl!)
              : null,
          child: candidate.photoUrl == null
              ? Text(candidate.initial,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0a1628)))
              : null,
        ),
        title: Text(candidate.name,
            style: const TextStyle(
                fontWeight: FontWeight.w600, color: Colors.white)),
        subtitle: Text(candidate.department,
            style:
                const TextStyle(fontSize: 12, color: Colors.white38)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon:
                  const Icon(Icons.edit_outlined, color: Colors.white54),
              onPressed: onEdit,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline,
                  color: Colors.redAccent),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Delete Candidate'),
                    content: Text(
                        'Remove ${candidate.name} from this position?'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel')),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          onDelete();
                        },
                        child: const Text('Delete',
                            style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
