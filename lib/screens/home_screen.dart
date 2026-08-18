import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/auth_provider.dart';
import '../providers/election_provider.dart';
import '../models/election.dart';
import '../widgets/status_badge.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<ElectionProvider>();
      provider.loadElections();
      provider.syncOfflineVotes();
      
      // Request notification permissions
      try {
        final messaging = FirebaseMessaging.instance;
        await messaging.requestPermission();
      } catch (e) {
        debugPrint('FCM Permission Error: $e');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<ElectionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('HUSU Elections'),
        actions: [
          if (auth.isAdmin)
            IconButton(
              icon: const Icon(Icons.admin_panel_settings),
              tooltip: 'Admin Panel',
              onPressed: () =>
                  Navigator.pushNamed(context, '/admin/dashboard'),
            ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profile',
            onPressed: () => Navigator.pushNamed(context, '/profile'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.loadElections(),
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : provider.elections.isEmpty
                ? _EmptyState()
                : _ElectionList(
                    elections: provider.elections,
                    auth: auth,
                  ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.how_to_vote_outlined,
              size: 72, color: Colors.white.withOpacity(0.2)),
          const SizedBox(height: 18),
          Text('No Elections Available',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('Check back later for upcoming elections.',
              style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _ElectionList extends StatelessWidget {
  final List<Election> elections;
  final AuthProvider auth;

  const _ElectionList({required this.elections, required this.auth});

  @override
  Widget build(BuildContext context) {
    final active = elections.where((e) => e.isActive).toList();
    final published = elections.where((e) => e.isPublished).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Welcome card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: const Color(0xFFe8a020),
                  child: Text(
                    auth.appUser?.initial ?? '?',
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0a1628)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome, ${auth.appUser?.name.split(' ').first ?? 'Student'}!',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium!
                            .copyWith(fontSize: 18),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Exercise your democratic right.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Announcements
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('announcements')
            .where('isActive', isEqualTo: true)
            .orderBy('createdAt', descending: true)
            .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const SizedBox.shrink();
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(
                    icon: Icons.campaign,
                    title: 'Announcements',
                    color: Colors.cyan),
                const SizedBox(height: 10),
                ...snapshot.data!.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return Card(
                    color: const Color(0xFF1a3a6b).withOpacity(0.5),
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Colors.cyan.withOpacity(0.5), width: 1),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.info_outline, color: Colors.cyan, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(data['title'] as String? ?? 'Announcement', 
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(data['message'] as String? ?? '', style: const TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 24),
              ],
            );
          },
        ),

        // Active elections
        if (active.isNotEmpty) ...[
          _SectionTitle(
              icon: Icons.how_to_vote,
              title: 'active_elections'.tr(),
              color: const Color(0xFF22c55e)),
          const SizedBox(height: 10),
          ...active.map((e) => _ElectionCard(election: e)),
          const SizedBox(height: 24),
        ],

        // Past elections
        if (published.isNotEmpty) ...[
          _SectionTitle(
              icon: Icons.emoji_events,
              title: 'past_elections'.tr(),
              color: const Color(0xFFfbbf24)),
          const SizedBox(height: 10),
          ...published.map((e) => _ElectionCard(election: e)),
        ],

        if (active.isEmpty && published.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text('No elections to show.',
                  style: Theme.of(context).textTheme.bodyMedium),
            ),
          ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  const _SectionTitle(
      {required this.icon, required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, color: color, size: 20),
      const SizedBox(width: 8),
      Text(title, style: Theme.of(context).textTheme.headlineMedium),
    ]);
  }
}

class _ElectionCard extends StatelessWidget {
  final Election election;
  const _ElectionCard({required this.election});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          if (election.isPublished) {
            Navigator.pushNamed(context, '/results',
                arguments: election.id);
          } else {
            Navigator.pushNamed(context, '/election-detail',
                arguments: election.id);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(election.title,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium!
                            .copyWith(fontSize: 17)),
                  ),
                  StatusBadge(status: election.status),
                ],
              ),
              if (election.description.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  election.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              if (election.endDate != null) ...[
                const SizedBox(height: 8),
                Row(children: [
                  const Icon(Icons.schedule,
                      size: 13, color: Colors.white38),
                  const SizedBox(width: 5),
                  Text(
                    election.isActive
                        ? 'Ends: ${_fmt(election.endDate!)}'
                        : 'Ended: ${_fmt(election.endDate!)}',
                    style: const TextStyle(
                        color: Colors.white38, fontSize: 12),
                  ),
                ]),
              ],
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    election.isPublished ? 'View Results →' : 'View Details →',
                    style: const TextStyle(
                        color: Color(0xFFe8a020),
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _fmt(DateTime dt) => '${dt.day}/${dt.month}/${dt.year}';
}
