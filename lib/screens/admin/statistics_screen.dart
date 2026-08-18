import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/election_provider.dart';
import '../../models/election.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  Election? _selectedElection;
  Map<String, dynamic> _stats = {};
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ElectionProvider>().loadElections(adminView: true);
    });
  }

  Future<void> _loadStats(String electionId) async {
    setState(() => _loading = true);
    final stats = await context
        .read<ElectionProvider>()
        .getElectionStats(electionId);
    setState(() {
      _stats = stats;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ElectionProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Overall summary
          Text('Overall Summary',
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
                  value: '${provider.elections.length}',
                  icon: Icons.ballot_outlined,
                  color: const Color(0xFF1a3a6b)),
              _StatCard(
                  label: 'Active Now',
                  value:
                      '${provider.elections.where((e) => e.isActive).length}',
                  icon: Icons.play_circle_outline,
                  color: const Color(0xFF22c55e)),
              _StatCard(
                  label: 'Completed',
                  value:
                      '${provider.elections.where((e) => e.isPublished || e.isClosed).length}',
                  icon: Icons.check_circle_outline,
                  color: const Color(0xFFe8a020)),
              _StatCard(
                  label: 'Drafts',
                  value:
                      '${provider.elections.where((e) => e.isDraft).length}',
                  icon: Icons.edit_outlined,
                  color: Colors.blueGrey),
            ],
          ),
          const SizedBox(height: 28),

          // Per-election stats
          Text('Per Election Stats',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          DropdownButtonFormField<Election>(
            value: _selectedElection,
            decoration: const InputDecoration(
              labelText: 'Select Election',
              prefixIcon:
                  Icon(Icons.ballot_outlined, color: Color(0xFFe8a020)),
            ),
            dropdownColor: const Color(0xFF0f2040),
            items: provider.elections
                .map((e) =>
                    DropdownMenuItem(value: e, child: Text(e.title)))
                .toList(),
            onChanged: (e) {
              setState(() => _selectedElection = e);
              if (e != null) _loadStats(e.id);
            },
          ),
          const SizedBox(height: 16),

          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_selectedElection != null && _stats.isNotEmpty)
            _ElectionStatsCard(
                election: _selectedElection!, stats: _stats),

          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _ElectionStatsCard extends StatelessWidget {
  final Election election;
  final Map<String, dynamic> stats;

  const _ElectionStatsCard(
      {required this.election, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(election.title,
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium!
                    .copyWith(fontSize: 17)),
            const SizedBox(height: 16),
            _StatRow(
                icon: Icons.how_to_vote,
                label: 'Total Votes Cast',
                value: '${stats['totalVotes'] ?? 0}',
                color: const Color(0xFFe8a020)),
            const Divider(color: Colors.white10),
            _StatRow(
                icon: Icons.people_outline,
                label: 'Unique Voters',
                value: '${stats['uniqueVoters'] ?? 0}',
                color: const Color(0xFF22c55e)),
            const Divider(color: Colors.white10),
            _StatRow(
                icon: Icons.list_alt_outlined,
                label: 'Positions',
                value: '${stats['totalPositions'] ?? 0}',
                color: Colors.blueAccent),
            const Divider(color: Colors.white10),
            _StatRow(
                icon: Icons.person_outline,
                label: 'Candidates',
                value: '${stats['totalCandidates'] ?? 0}',
                color: Colors.purpleAccent),
            const Divider(color: Colors.white10),
            _StatRow(
                icon: Icons.pie_chart_outline,
                label: 'Voter Turnout',
                value: '${(stats['turnoutPercentage'] ?? 0).toStringAsFixed(1)}%',
                color: Colors.cyan),
            const SizedBox(height: 24),
            
            // Voter Turnout Chart
            if (stats['totalEligibleVoters'] != null && (stats['totalEligibleVoters'] as int) > 0) ...[
              const Text('Turnout Visualization', style: TextStyle(color: Colors.white70, fontSize: 14)),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 40,
                    sections: [
                      PieChartSectionData(
                        value: (stats['uniqueVoters'] as int? ?? 0).toDouble(),
                        title: '${stats['uniqueVoters']}',
                        color: const Color(0xFF22c55e),
                        radius: 50,
                        titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      PieChartSectionData(
                        value: ((stats['totalEligibleVoters'] as int? ?? 0) - (stats['uniqueVoters'] as int? ?? 0)).toDouble().clamp(0.0, double.infinity),
                        title: 'Unvoted',
                        color: Colors.white.withOpacity(0.1),
                        radius: 50,
                        titleStyle: const TextStyle(fontSize: 12, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.bar_chart,
                    color: Color(0xFFe8a020)),
                label: const Text('View Full Results',
                    style: TextStyle(color: Color(0xFFe8a020))),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(
                      color: Color(0xFFe8a020), width: 1),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => Navigator.pushNamed(context, '/results',
                    arguments: election.id),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _StatRow(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
              child: Text(label,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 14))),
          Text(value,
              style: TextStyle(
                  color: color,
                  fontSize: 20,
                  fontWeight: FontWeight.w800)),
        ],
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
