import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final config = _getStatusConfig(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: config.color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: config.color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            config.icon,
            size: 16,
            color: config.color,
          ),
          const SizedBox(width: 6),
          Text(
            config.label,
            style: TextStyle(
              color: config.color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  _StatusConfig _getStatusConfig(String status) {
    switch (status) {
      case 'active':
        return _StatusConfig(
          color: const Color(0xFF22c55e),
          icon: Icons.play_circle,
          label: 'Voting Open',
        );
      case 'published':
        return _StatusConfig(
          color: const Color(0xFFe8a020),
          icon: Icons.emoji_events,
          label: 'Results Published',
        );
      case 'draft':
        return _StatusConfig(
          color: Colors.grey,
          icon: Icons.edit,
          label: 'Draft',
        );
      default:
        return _StatusConfig(
          color: Colors.grey,
          icon: Icons.lock,
          label: 'Closed',
        );
    }
  }
}

class _StatusConfig {
  final Color color;
  final IconData icon;
  final String label;

  _StatusConfig({
    required this.color,
    required this.icon,
    required this.label,
  });
}
