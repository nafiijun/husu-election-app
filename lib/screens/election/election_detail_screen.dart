import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/election_provider.dart';
import '../../models/election.dart';
import '../../models/position.dart';
import '../../models/candidate.dart';
import '../../widgets/status_badge.dart';
import '../../services/biometric_auth_service.dart';

class ElectionDetailScreen extends StatefulWidget {
  const ElectionDetailScreen({super.key});

  @override
  State<ElectionDetailScreen> createState() => _ElectionDetailScreenState();
}

class _ElectionDetailScreenState extends State<ElectionDetailScreen> {
  Election? _election;
  List<_PositionWithCandidates> _sections = [];
  bool _loading = true;
  bool _firstLoad = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_firstLoad) {
      _firstLoad = false;
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final electionId =
        ModalRoute.of(context)!.settings.arguments as String;
    final provider = context.read<ElectionProvider>();

    final election = await provider.getElection(electionId);
    if (election == null) {
      setState(() => _loading = false);
      return;
    }

    final positions = await provider.getPositions(electionId);
    final sections = <_PositionWithCandidates>[];
    for (final pos in positions) {
      final candidates = await provider.getCandidates(pos.id);
      sections.add(_PositionWithCandidates(
          position: pos, candidates: candidates));
    }

    setState(() {
      _election = election;
      _sections = sections;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_election == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Election')),
        body: const Center(child: Text('Election not found')),
      );
    }

    final auth = context.watch<AuthProvider>();
    final userId = auth.firebaseUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(_election!.title),
        actions: [
          if (_election!.isPublished)
            TextButton.icon(
              icon: const Icon(Icons.bar_chart, color: Color(0xFFe8a020)),
              label: const Text('Results',
                  style: TextStyle(color: Color(0xFFe8a020))),
              onPressed: () => Navigator.pushNamed(context, '/results',
                  arguments: _election!.id),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Header card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusBadge(status: _election!.status),
                    const SizedBox(height: 12),
                    Text(_election!.title,
                        style: Theme.of(context).textTheme.headlineMedium),
                    if (_election!.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(_election!.description,
                          style: Theme.of(context).textTheme.bodyMedium),
                    ],
                    if (_election!.endDate != null) ...[
                      const SizedBox(height: 8),
                      Row(children: [
                        const Icon(Icons.schedule,
                            size: 14, color: Colors.white38),
                        const SizedBox(width: 6),
                        Text(
                          'Ends: ${_formatDate(_election!.endDate!)}',
                          style: const TextStyle(
                              color: Colors.white38, fontSize: 12),
                        ),
                      ]),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Positions + candidates
            if (_sections.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('No positions found for this election.',
                      style: TextStyle(color: Colors.white38)),
                ),
              )
            else
              ..._sections.map((section) => _PositionSection(
                    section: section,
                    election: _election!,
                    userId: userId,
                    canVote: auth.canVote() && _election!.isActive,
                    onVoted: _load,
                  )),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

class _PositionWithCandidates {
  final Position position;
  final List<Candidate> candidates;
  _PositionWithCandidates(
      {required this.position, required this.candidates});
}

class _PositionSection extends StatefulWidget {
  final _PositionWithCandidates section;
  final Election election;
  final String userId;
  final bool canVote;
  final VoidCallback onVoted;

  const _PositionSection({
    required this.section,
    required this.election,
    required this.userId,
    required this.canVote,
    required this.onVoted,
  });

  @override
  State<_PositionSection> createState() => _PositionSectionState();
}

class _PositionSectionState extends State<_PositionSection> {
  bool _hasVoted = false;
  bool _checkingVote = true;

  @override
  void initState() {
    super.initState();
    _checkVoteStatus();
  }

  Future<void> _checkVoteStatus() async {
    if (widget.userId.isEmpty) {
      setState(() => _checkingVote = false);
      return;
    }
    final provider = context.read<ElectionProvider>();
    final voted = await provider.hasUserVotedForPosition(
        widget.userId, widget.section.position.id);
    if (mounted) setState(() {
      _hasVoted = voted;
      _checkingVote = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Position header
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              const Icon(Icons.how_to_vote,
                  color: Color(0xFFe8a020), size: 18),
              const SizedBox(width: 8),
              Text(
                widget.section.position.title,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium!
                    .copyWith(fontSize: 17),
              ),
              if (_hasVoted) ...[
                const Spacer(),
                const Icon(Icons.check_circle,
                    color: Color(0xFF22c55e), size: 16),
                const SizedBox(width: 4),
                const Text('Voted',
                    style: TextStyle(
                        color: Color(0xFF22c55e),
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ],
            ],
          ),
        ),

        if (_checkingVote)
          const Center(
              child: Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(strokeWidth: 2),
          ))
        else if (widget.section.candidates.isEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Text('No candidates for this position.',
                style: TextStyle(color: Colors.white38, fontSize: 13)),
          )
        else
          ...widget.section.candidates.map((c) => _CandidateRow(
                candidate: c,
                position: widget.section.position,
                election: widget.election,
                userId: widget.userId,
                canVote: widget.canVote && !_hasVoted,
                onVoted: () {
                  setState(() => _hasVoted = true);
                  widget.onVoted();
                },
              )),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _CandidateRow extends StatelessWidget {
  final Candidate candidate;
  final Position position;
  final Election election;
  final String userId;
  final bool canVote;
  final VoidCallback onVoted;

  const _CandidateRow({
    required this.candidate,
    required this.position,
    required this.election,
    required this.userId,
    required this.canVote,
    required this.onVoted,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () async {
          final result = await Navigator.pushNamed(
            context,
            '/candidate-profile',
            arguments: {
              'candidate': candidate,
              'position': position,
              'canVote': canVote,
            },
          );
          if (result == 'vote') {
            _castVote(context);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: const Color(0xFFe8a020),
                backgroundImage: candidate.photoUrl != null
                    ? NetworkImage(candidate.photoUrl!)
                    : null,
                child: candidate.photoUrl == null
                    ? Text(candidate.initial,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0a1628),
                            fontSize: 20))
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(candidate.name,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                    Text(candidate.department,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.white54)),
                  ],
                ),
              ),
              if (canVote)
                ElevatedButton(
                  onPressed: () => _castVote(context),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    textStyle: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  child: const Text('Vote'),
                )
              else
                const Icon(Icons.chevron_right, color: Colors.white38),
            ],
          ),
        ),
      ),
    );
  }

  void _castVote(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirm Your Vote'),
        content: Text(
            'Vote for ${candidate.name} as ${position.title}?\n\nThis cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              
              // Biometric Auth check
              final authService = BiometricAuthService();
              bool isAuthenticated = false;
              if (await authService.canCheckBiometrics()) {
                isAuthenticated = await authService.authenticate();
              } else {
                isAuthenticated = true; // Fallback if no biometrics
              }
              
              if (!isAuthenticated) {
                 if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Authentication failed. Cannot cast vote.'), backgroundColor: Colors.red),
                    );
                 }
                 return;
              }

              final provider = context.read<ElectionProvider>();
              final success = await provider.castVote(
                userId: userId,
                candidateId: candidate.id,
                positionId: position.id,
                electionId: election.id,
              );
              if (context.mounted) {
                if (success) {
                  Navigator.pushNamed(
                    context,
                    '/vote-success',
                    arguments: {
                      'candidateName': candidate.name,
                      'positionTitle': position.title,
                      'electionId': election.id,
                    },
                  ).then((_) => onVoted());
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          provider.error ?? 'Failed to cast vote'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}
