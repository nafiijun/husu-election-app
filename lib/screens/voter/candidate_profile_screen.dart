import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/candidate.dart';
import '../../models/position.dart';

class CandidateProfileScreen extends StatelessWidget {
  const CandidateProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments
        as Map<String, dynamic>;
    final candidate = args['candidate'] as Candidate;
    final position = args['position'] as Position;
    final canVote = args['canVote'] as bool? ?? false;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Hero App Bar
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: const Color(0xFF0a1628),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF1a3a6b), Color(0xFF0a1628)],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 60),
                    // Avatar
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: const Color(0xFFe8a020),
                      backgroundImage: candidate.photoUrl != null
                          ? NetworkImage(candidate.photoUrl!)
                          : null,
                      child: candidate.photoUrl == null
                          ? Text(
                              candidate.initial,
                              style: const TextStyle(
                                  fontSize: 44,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0a1628)),
                            )
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      candidate.name,
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      candidate.department,
                      style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.65)),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFe8a020).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: const Color(0xFFe8a020).withOpacity(0.4)),
                      ),
                      child: Text(
                        'Running for: ${position.title}',
                        style: const TextStyle(
                            color: Color(0xFFe8a020),
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Manifesto
                  if (candidate.manifesto != null &&
                      candidate.manifesto!.isNotEmpty) ...[
                    _SectionHeader(
                        icon: Icons.article_outlined, title: 'Manifesto'),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Text(
                          candidate.manifesto!,
                          style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              height: 1.7),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Info card
                  _SectionHeader(
                      icon: Icons.info_outline, title: 'Candidate Info'),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _InfoRow(
                              label: 'Full Name', value: candidate.name),
                          const Divider(color: Colors.white12),
                          _InfoRow(
                              label: 'Department',
                              value: candidate.department),
                          const Divider(color: Colors.white12),
                          _InfoRow(
                              label: 'Position', value: position.title),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Campaign Materials Button
                  if (candidate.campaignLink != null && candidate.campaignLink!.isNotEmpty) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.link, color: Color(0xFFe8a020)),
                        label: const Text('View Campaign Materials', style: TextStyle(color: Color(0xFFe8a020))),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFe8a020), width: 1),
                        ),
                        onPressed: () async {
                          final url = Uri.parse(candidate.campaignLink!);
                          if (await canLaunchUrl(url)) {
                            await launchUrl(url, mode: LaunchMode.externalApplication);
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Vote button
                  if (canVote)
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.how_to_vote),
                        label: const Text('Vote for this Candidate'),
                        onPressed: () =>
                            Navigator.pop(context, 'vote'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFe8a020), size: 20),
        const SizedBox(width: 8),
        Text(title,
            style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                fontSize: 18)),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(
                    color: Colors.white54, fontSize: 13)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    color: Colors.white, fontSize: 14,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
