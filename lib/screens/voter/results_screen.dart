import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/election.dart';
import '../../models/position.dart';
import '../../models/candidate.dart';
import '../../providers/election_provider.dart';
import 'package:share_plus/share_plus.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  Election? _election;
  List<_PositionResult> _results = [];
  bool _loading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  Future<void> _load() async {
    final electionId =
        ModalRoute.of(context)!.settings.arguments as String;
    final provider = context.read<ElectionProvider>();

    final election = await provider.getElection(electionId);
    if (election == null) {
      setState(() => _loading = false);
      return;
    }

    final positions = await provider.getPositions(electionId);
    final results = <_PositionResult>[];

    for (final pos in positions) {
      final candidates = await provider.getCandidates(pos.id);
      final counts = await provider.getVoteCountsForPosition(pos.id);
      final total =
          counts.values.fold<int>(0, (sum, c) => sum + c);

      // Sort by votes descending
      candidates.sort((a, b) =>
          (counts[b.id] ?? 0).compareTo(counts[a.id] ?? 0));

      results.add(_PositionResult(
        position: pos,
        candidates: candidates,
        voteCounts: counts,
        totalVotes: total,
      ));
    }

    setState(() {
      _election = election;
      _results = results;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }

    if (_election == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Results')),
        body: const Center(child: Text('Election not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Election Results'),
        actions: [
          if (_election != null && _results.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: _shareResults,
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _loading = true);
              _load();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() => _loading = true);
          await _load();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Election header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.emoji_events,
                            color: Color(0xFFe8a020), size: 22),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _election!.title,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium,
                          ),
                        ),
                      ],
                    ),
                    if (_election!.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(_election!.description,
                          style: Theme.of(context).textTheme.bodyMedium),
                    ],
                    const SizedBox(height: 10),
                    _StatusChip(status: _election!.status),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            if (_results.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Text(
                    'No results available yet.',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
              )
            else
              ..._results.map((r) => _PositionResultCard(result: r)),
          ],
        ),
      ),
    );
  }

  void _shareResults() {
    if (_election == null || _results.isEmpty) return;
    
    StringBuffer sb = StringBuffer();
    sb.writeln('🗳️ HUSU Election Results: ${_election!.title}\n');
    
    for (var res in _results) {
      sb.writeln('📍 ${res.position.title}:');
      if (res.candidates.isNotEmpty) {
        final winner = res.candidates.first;
        final votes = res.voteCounts[winner.id] ?? 0;
        sb.writeln('🏆 Winner: ${winner.name} ($votes votes)');
      }
      sb.writeln('');
    }
    
    sb.writeln('View full details in the HUSU Election App!');
    
    Share.share(sb.toString(), subject: 'HUSU Election Results');
  }
}

class _PositionResult {
  final Position position;
  final List<Candidate> candidates;
  final Map<String, int> voteCounts;
  final int totalVotes;

  _PositionResult({
    required this.position,
    required this.candidates,
    required this.voteCounts,
    required this.totalVotes,
  });
}

class _PositionResultCard extends StatelessWidget {
  final _PositionResult result;
  const _PositionResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            result.position.title,
            style: Theme.of(context)
                .textTheme
                .headlineMedium!
                .copyWith(fontSize: 17),
          ),
        ),
        ...result.candidates.asMap().entries.map((entry) {
          final rank = entry.key;
          final candidate = entry.value;
          final votes = result.voteCounts[candidate.id] ?? 0;
          final pct = result.totalVotes > 0
              ? (votes / result.totalVotes * 100)
              : 0.0;
          final isWinner = rank == 0 && result.totalVotes > 0;

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: isWinner
                  ? const BorderSide(
                      color: Color(0xFFe8a020), width: 1.5)
                  : BorderSide.none,
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Rank
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: isWinner
                              ? const Color(0xFFe8a020).withOpacity(0.15)
                              : Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            isWinner ? '🏆' : '#${rank + 1}',
                            style: TextStyle(
                                fontSize: isWinner ? 18 : 14,
                                fontWeight: FontWeight.bold,
                                color: isWinner
                                    ? const Color(0xFFe8a020)
                                    : Colors.white60),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Avatar
                      CircleAvatar(
                        radius: 24,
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
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              candidate.name,
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: isWinner
                                      ? const Color(0xFFe8a020)
                                      : Colors.white),
                            ),
                            Text(candidate.department,
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.white54)),
                          ],
                        ),
                      ),
                      Text(
                        '$votes vote${votes != 1 ? 's' : ''}',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isWinner
                                ? const Color(0xFFe8a020)
                                : Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Progress bar
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: pct / 100,
                            minHeight: 7,
                            backgroundColor:
                                Colors.white.withOpacity(0.08),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isWinner
                                  ? const Color(0xFFe8a020)
                                  : const Color(0xFF1a3a6b),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 44,
                        child: Text(
                          '${pct.toStringAsFixed(1)}%',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                              fontSize: 12,
                              color: isWinner
                                  ? const Color(0xFFe8a020)
                                  : Colors.white54),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Text(
            'Total votes cast: ${result.totalVotes}',
            style: const TextStyle(fontSize: 12, color: Colors.white38),
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (status) {
      case 'active':
        color = const Color(0xFF22c55e);
        label = 'Voting Open';
        break;
      case 'published':
        color = const Color(0xFFe8a020);
        label = 'Results Published';
        break;
      case 'closed':
        color = Colors.blueAccent;
        label = 'Closed';
        break;
      default:
        color = Colors.grey;
        label = 'Draft';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}
