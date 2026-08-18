import 'package:flutter/material.dart';
import 'status_badge.dart';

class ElectionCard extends StatelessWidget {
  final Map<String, dynamic> election;
  final String userId;
  final VoidCallback onTap;

  const ElectionCard({
    super.key,
    required this.election,
    required this.userId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final status = election['status'] as String;
    final title = election['title'] as String;
    final position = election['position'] as String;
    final votes = election['votes'] as Map<String, dynamic>? ?? {};
    final totalVotes = votes.length;
    final hasVoted = votes.containsKey(userId);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  StatusBadge(status: status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Position: ${_getPositionLabel(position)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.how_to_vote,
                    size: 16,
                    color: const Color(0xFFe8a020),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$totalVotes vote${totalVotes != 1 ? 's' : ''}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (status == 'active' && hasVoted) ...[
                    const SizedBox(width: 16),
                    const Icon(
                      Icons.check_circle,
                      size: 16,
                      color: Color(0xFF22c55e),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Voted',
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: const Color(0xFF22c55e),
                          ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getPositionLabel(String position) {
    const labels = {
      'president': 'President',
      'vicePresident': 'Vice President',
      'generalSecretary': 'General Secretary',
      'generalSpeaker': 'General Speaker',
      'generalAuditor': 'General Auditor',
    };
    return labels[position] ?? position;
  }
}
