import 'package:flutter/material.dart';
import '../models/user.dart';

class NomineeCard extends StatelessWidget {
  final AppUser nominee;
  final bool showVoteCount;
  final int? voteCount;
  final double? votePercentage;
  final int? rank;
  final bool isWinner;
  final VoidCallback? onTap;

  const NomineeCard({
    super.key,
    required this.nominee,
    this.showVoteCount = false,
    this.voteCount,
    this.votePercentage,
    this.rank,
    this.isWinner = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  // Rank or Winner Badge
                  if (showVoteCount) ...[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isWinner
                            ? const Color(0xFFe8a020).withOpacity(0.2)
                            : Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          isWinner ? '🏆' : '#$rank',
                          style: TextStyle(
                            fontSize: isWinner ? 20 : 16,
                            fontWeight: FontWeight.bold,
                            color: isWinner ? const Color(0xFFe8a020) : Colors.white70,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],

                  // Avatar
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: const Color(0xFFe8a020),
                    backgroundImage: nominee.image != null
                        ? NetworkImage(nominee.image!)
                        : null,
                    child: nominee.image == null
                        ? Text(
                            nominee.initial,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0a1628),
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 16),

                  // Name and Role
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nominee.name,
                          style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                                fontSize: 18,
                              ),
                        ),
                        Text(
                          nominee.role,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),

                  // Vote Button or Arrow
                  if (onTap != null && !showVoteCount)
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFe8a020),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.how_to_vote,
                        color: Color(0xFF0a1628),
                        size: 20,
                      ),
                    )
                  else if (onTap != null)
                    const Icon(Icons.chevron_right, color: Colors.white54),
                ],
              ),

              // Bio
              if (nominee.bio != null && !showVoteCount) ...[
                const SizedBox(height: 12),
                Text(
                  nominee.bio!,
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              // Vote Count and Progress Bar
              if (showVoteCount && voteCount != null && votePercentage != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: votePercentage! / 100,
                          minHeight: 8,
                          backgroundColor: Colors.white.withOpacity(0.1),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isWinner ? const Color(0xFFe8a020) : const Color(0xFF1a3a6b),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$voteCount vote${voteCount! != 1 ? 's' : ''} (${votePercentage!.toStringAsFixed(0)}%)',
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isWinner ? const Color(0xFFe8a020) : Colors.white70,
                          ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
