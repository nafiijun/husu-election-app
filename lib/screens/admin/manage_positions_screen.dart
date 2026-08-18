import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/election_provider.dart';
import '../../models/election.dart';
import '../../models/position.dart';

class ManagePositionsScreen extends StatefulWidget {
  const ManagePositionsScreen({super.key});

  @override
  State<ManagePositionsScreen> createState() => _ManagePositionsScreenState();
}

class _ManagePositionsScreenState extends State<ManagePositionsScreen> {
  Election? _selectedElection;
  List<Position> _positions = [];
  bool _loadingPositions = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ElectionProvider>().loadElections(adminView: true);
    });
  }

  Future<void> _loadPositions(String electionId) async {
    setState(() => _loadingPositions = true);
    final positions = await context
        .read<ElectionProvider>()
        .getPositions(electionId);
    setState(() {
      _positions = positions;
      _loadingPositions = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ElectionProvider>();
    final elections = provider.elections;

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Positions')),
      floatingActionButton: _selectedElection != null
          ? FloatingActionButton.extended(
              onPressed: () => _showAddDialog(context),
              backgroundColor: const Color(0xFFe8a020),
              foregroundColor: const Color(0xFF0a1628),
              icon: const Icon(Icons.add),
              label: const Text('Add Position'),
            )
          : null,
      body: Column(
        children: [
          // Election picker
          Padding(
            padding: const EdgeInsets.all(16),
            child: DropdownButtonFormField<Election>(
              value: _selectedElection,
              decoration: const InputDecoration(
                labelText: 'Select Election',
                prefixIcon:
                    Icon(Icons.ballot_outlined, color: Color(0xFFe8a020)),
              ),
              dropdownColor: const Color(0xFF0f2040),
              items: elections.map((e) {
                return DropdownMenuItem(value: e, child: Text(e.title));
              }).toList(),
              onChanged: (e) {
                setState(() => _selectedElection = e);
                if (e != null) _loadPositions(e.id);
              },
            ),
          ),

          // Positions list
          Expanded(
            child: _selectedElection == null
                ? const Center(
                    child: Text('Select an election to manage positions.',
                        style: TextStyle(color: Colors.white38)))
                : _loadingPositions
                    ? const Center(child: CircularProgressIndicator())
                    : _positions.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.list_alt_outlined,
                                    size: 56,
                                    color: Colors.white.withOpacity(0.2)),
                                const SizedBox(height: 12),
                                const Text('No positions yet.',
                                    style:
                                        TextStyle(color: Colors.white38)),
                              ],
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16),
                            itemCount: _positions.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, i) =>
                                _PositionTile(
                              position: _positions[i],
                              onDelete: () async {
                                await context
                                    .read<ElectionProvider>()
                                    .deletePosition(_positions[i].id);
                                _loadPositions(_selectedElection!.id);
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final maxVotesCtrl = TextEditingController(text: '1');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Position'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: titleCtrl,
                decoration:
                    const InputDecoration(labelText: 'Position Title *'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: maxVotesCtrl,
                decoration: const InputDecoration(
                    labelText: 'Max Votes',
                    helperText: 'How many winners from this position'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  if (int.tryParse(v) == null) return 'Must be a number';
                  return null;
                },
              ),
            ],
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
              await context.read<ElectionProvider>().createPosition(
                    electionId: _selectedElection!.id,
                    title: titleCtrl.text.trim(),
                    maxVotes: int.parse(maxVotesCtrl.text),
                  );
              _loadPositions(_selectedElection!.id);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _PositionTile extends StatelessWidget {
  final Position position;
  final VoidCallback onDelete;
  const _PositionTile(
      {required this.position, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFF1a3a6b),
          child:
              Icon(Icons.how_to_vote_outlined, color: Color(0xFFe8a020)),
        ),
        title: Text(position.title,
            style: const TextStyle(
                fontWeight: FontWeight.w600, color: Colors.white)),
        subtitle: Text('Max winners: ${position.maxVotes}',
            style: const TextStyle(fontSize: 12, color: Colors.white38)),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          onPressed: () {
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Delete Position'),
                content: Text(
                    'Delete "${position.title}"? All candidates in this position will also be removed.'),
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
      ),
    );
  }
}
