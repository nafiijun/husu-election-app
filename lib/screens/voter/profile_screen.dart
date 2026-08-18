import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.appUser;

    if (user == null) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign Out',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Sign Out'),
                  content: const Text('Are you sure you want to sign out?'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel')),
                    TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Sign Out',
                            style: TextStyle(color: Colors.red))),
                  ],
                ),
              );
              if (confirm == true) {
                await auth.signOut();
                if (context.mounted) {
                  Navigator.pushReplacementNamed(context, '/login');
                }
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Avatar + name section
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: const Color(0xFFe8a020),
                  backgroundImage:
                      user.image != null ? NetworkImage(user.image!) : null,
                  child: user.image == null
                      ? Text(
                          user.initial,
                          style: const TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0a1628)),
                        )
                      : null,
                ),
                const SizedBox(height: 14),
                Text(
                  user.name,
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: const TextStyle(fontSize: 13, color: Colors.white54),
                ),
                const SizedBox(height: 8),
                _RoleBadge(role: user.role),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Verification status
          _InfoCard(
            child: Row(
              children: [
                Icon(
                  auth.isEmailVerified
                      ? Icons.verified
                      : Icons.pending_outlined,
                  color: auth.isEmailVerified
                      ? const Color(0xFF22c55e)
                      : const Color(0xFFe8a020),
                ),
                const SizedBox(width: 12),
                Text(
                  auth.isEmailVerified
                      ? 'Email Verified'
                      : 'Email Not Verified',
                  style: TextStyle(
                    color: auth.isEmailVerified
                        ? const Color(0xFF22c55e)
                        : const Color(0xFFe8a020),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (!auth.isEmailVerified) ...[
                  const Spacer(),
                  TextButton(
                    onPressed: () async {
                      await auth.resendVerificationEmail();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Verification email sent'),
                            backgroundColor: Color(0xFF22c55e),
                          ),
                        );
                      }
                    },
                    child: const Text('Verify',
                        style: TextStyle(color: Color(0xFFe8a020))),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Profile Details
          _InfoCard(
            child: Column(
              children: [
                _DetailRow(
                    icon: Icons.badge_outlined,
                    label: 'Student ID',
                    value: user.studentId.isEmpty ? '—' : user.studentId),
                const Divider(color: Colors.white10),
                _DetailRow(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: user.email),
                const Divider(color: Colors.white10),
                _DetailRow(
                    icon: Icons.phone_outlined,
                    label: 'Phone',
                    value: user.phone ?? '—'),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Sign Out button
          SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.logout, color: Colors.redAccent),
              label: const Text('Sign Out',
                  style: TextStyle(color: Colors.redAccent)),
              style: OutlinedButton.styleFrom(
                side:
                    const BorderSide(color: Colors.redAccent, width: 1),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                await auth.signOut();
                if (context.mounted) {
                  Navigator.pushReplacementNamed(context, '/login');
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final String role;
  const _RoleBadge({required this.role});

  @override
  Widget build(BuildContext context) {
    final isAdmin = role == 'admin';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: (isAdmin ? const Color(0xFFe8a020) : const Color(0xFF22c55e))
            .withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (isAdmin ? const Color(0xFFe8a020) : const Color(0xFF22c55e))
              .withOpacity(0.4),
        ),
      ),
      child: Text(
        isAdmin ? 'Admin' : 'Voter',
        style: TextStyle(
          color: isAdmin ? const Color(0xFFe8a020) : const Color(0xFF22c55e),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Widget child;
  const _InfoCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _DetailRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFe8a020), size: 18),
          const SizedBox(width: 12),
          SizedBox(
              width: 90,
              child: Text(label,
                  style: const TextStyle(
                      color: Colors.white54, fontSize: 13))),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
