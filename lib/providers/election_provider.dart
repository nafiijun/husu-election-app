import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/election.dart';
import '../models/position.dart';
import '../models/candidate.dart';
import '../models/vote.dart';

class ElectionProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<Election> _elections = [];
  bool _isLoading = false;
  String? _error;

  List<Election> get elections => _elections;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Election> get activeElections =>
      _elections.where((e) => e.isActive).toList();

  List<Election> get publishedElections =>
      _elections.where((e) => e.isPublished).toList();

  // ─── Elections ──────────────────────────────────────────────────────────────

  Future<void> loadElections({bool adminView = false}) async {
    _setLoading(true);
    try {
      // Fetch all elections ordered by date — no composite index needed.
      // Status filtering is done in Dart to avoid requiring a Firestore index.
      final snap = await _db
          .collection('elections')
          .orderBy('createdAt', descending: true)
          .get();

      final all = snap.docs
          .map((d) => Election.fromMap(d.id, d.data()))
          .toList();

      if (!adminView) {
        // Voters only see active / published elections
        _elections = all
            .where((e) => e.status == 'active' || e.status == 'published')
            .toList();
      } else {
        _elections = all;
      }
      _setLoading(false);
    } catch (e) {
      _error = 'Failed to load elections: $e';
      _setLoading(false);
    }
  }

  Future<Election?> getElection(String electionId) async {
    try {
      final doc = await _db.collection('elections').doc(electionId).get();
      if (doc.exists) return Election.fromMap(doc.id, doc.data()!);
    } catch (e) {
      debugPrint('getElection error: $e');
    }
    return null;
  }

  Future<bool> createElection({
    required String title,
    required String description,
    required DateTime startDate,
    DateTime? endDate,
  }) async {
    try {
      await _db.collection('elections').add({
        'title': title,
        'description': description,
        'status': 'draft',
        'startDate': Timestamp.fromDate(startDate),
        'endDate': endDate != null ? Timestamp.fromDate(endDate) : null,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await loadElections(adminView: true);
      return true;
    } catch (e) {
      _error = 'Failed to create election: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateElectionStatus(String electionId, String status) async {
    try {
      await _db
          .collection('elections')
          .doc(electionId)
          .update({'status': status});
      await loadElections(adminView: true);
      return true;
    } catch (e) {
      _error = 'Failed to update election: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteElection(String electionId) async {
    try {
      await _db.collection('elections').doc(electionId).delete();
      _elections.removeWhere((e) => e.id == electionId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to delete election: $e';
      notifyListeners();
      return false;
    }
  }

  // ─── Positions ──────────────────────────────────────────────────────────────

  Future<List<Position>> getPositions(String electionId) async {
    try {
      final snap = await _db
          .collection('positions')
          .where('electionId', isEqualTo: electionId)
          .get();
      return snap.docs
          .map((d) => Position.fromMap(d.id, d.data()))
          .toList();
    } catch (e) {
      debugPrint('getPositions error: $e');
      return [];
    }
  }

  Future<bool> createPosition({
    required String electionId,
    required String title,
    int maxVotes = 1,
  }) async {
    try {
      await _db.collection('positions').add({
        'electionId': electionId,
        'title': title,
        'maxVotes': maxVotes,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      _error = 'Failed to create position: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePosition(String positionId) async {
    try {
      await _db.collection('positions').doc(positionId).delete();
      return true;
    } catch (e) {
      _error = 'Failed to delete position: $e';
      notifyListeners();
      return false;
    }
  }

  // ─── Candidates ─────────────────────────────────────────────────────────────

  Future<List<Candidate>> getCandidates(String positionId) async {
    try {
      final snap = await _db
          .collection('candidates')
          .where('positionId', isEqualTo: positionId)
          .get();
      return snap.docs
          .map((d) => Candidate.fromMap(d.id, d.data()))
          .toList();
    } catch (e) {
      debugPrint('getCandidates error: $e');
      return [];
    }
  }

  Future<List<Candidate>> getCandidatesByElection(String electionId) async {
    try {
      // Get all positions for this election first
      final positions = await getPositions(electionId);
      final positionIds = positions.map((p) => p.id).toList();
      if (positionIds.isEmpty) return [];

      final snap = await _db
          .collection('candidates')
          .where('positionId', whereIn: positionIds)
          .get();
      return snap.docs
          .map((d) => Candidate.fromMap(d.id, d.data()))
          .toList();
    } catch (e) {
      debugPrint('getCandidatesByElection error: $e');
      return [];
    }
  }

  Future<bool> createCandidate({
    required String positionId,
    required String name,
    required String department,
    String? manifesto,
    String? photoUrl,
  }) async {
    try {
      await _db.collection('candidates').add({
        'positionId': positionId,
        'name': name,
        'department': department,
        'manifesto': manifesto,
        'photoUrl': photoUrl,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      _error = 'Failed to add candidate: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateCandidate(
      String candidateId, Map<String, dynamic> data) async {
    try {
      await _db.collection('candidates').doc(candidateId).update(data);
      return true;
    } catch (e) {
      _error = 'Failed to update candidate: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteCandidate(String candidateId) async {
    try {
      await _db.collection('candidates').doc(candidateId).delete();
      return true;
    } catch (e) {
      _error = 'Failed to delete candidate: $e';
      notifyListeners();
      return false;
    }
  }

  // ─── Voting ─────────────────────────────────────────────────────────────────

  Future<bool> castVote({
    required String userId,
    required String candidateId,
    required String positionId,
    required String electionId,
  }) async {
    try {
      // Guard: prevent duplicate vote for this position online
      final existing = await _db
          .collection('votes')
          .where('userId', isEqualTo: userId)
          .where('positionId', isEqualTo: positionId)
          .get();

      if (existing.docs.isNotEmpty) {
        _error = 'You have already voted for this position.';
        notifyListeners();
        return false;
      }

      // Check Connectivity
      final connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult == ConnectivityResult.none) {
        // Offline: save locally
        await _saveVoteOffline({
          'userId': userId,
          'candidateId': candidateId,
          'positionId': positionId,
          'electionId': electionId,
          'timestamp': DateTime.now().toIso8601String(),
        });
        return true;
      }

      await _db.collection('votes').add({
        'userId': userId,
        'candidateId': candidateId,
        'positionId': positionId,
        'electionId': electionId,
        'timestamp': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      _error = 'Failed to cast vote: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> _saveVoteOffline(Map<String, dynamic> voteData) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> offlineVotes = prefs.getStringList('offline_votes') ?? [];
    offlineVotes.add(jsonEncode(voteData));
    await prefs.setStringList('offline_votes', offlineVotes);
  }

  Future<void> syncOfflineVotes() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) return;

    final prefs = await SharedPreferences.getInstance();
    List<String> offlineVotes = prefs.getStringList('offline_votes') ?? [];
    if (offlineVotes.isEmpty) return;

    List<String> remaining = [];
    for (String voteStr in offlineVotes) {
      try {
        final Map<String, dynamic> data = jsonDecode(voteStr) as Map<String, dynamic>;
        
        // Check duplicate again before pushing
        final existing = await _db
            .collection('votes')
            .where('userId', isEqualTo: data['userId'])
            .where('positionId', isEqualTo: data['positionId'])
            .get();

        if (existing.docs.isEmpty) {
          await _db.collection('votes').add({
            'userId': data['userId'],
            'candidateId': data['candidateId'],
            'positionId': data['positionId'],
            'electionId': data['electionId'],
            'timestamp': FieldValue.serverTimestamp(),
          });
        }
      } catch (e) {
        debugPrint('Failed to sync offline vote: $e');
        remaining.add(voteStr);
      }
    }
    
    await prefs.setStringList('offline_votes', remaining);
  }

  Future<bool> hasUserVotedForPosition(
      String userId, String positionId) async {
    try {
      final snap = await _db
          .collection('votes')
          .where('userId', isEqualTo: userId)
          .where('positionId', isEqualTo: positionId)
          .get();
      return snap.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  Future<List<Vote>> getVotesForElection(String electionId) async {
    try {
      final snap = await _db
          .collection('votes')
          .where('electionId', isEqualTo: electionId)
          .get();
      return snap.docs.map((d) => Vote.fromMap(d.id, d.data())).toList();
    } catch (e) {
      return [];
    }
  }

  /// Returns { candidateId -> voteCount } for a position.
  Future<Map<String, int>> getVoteCountsForPosition(
      String positionId) async {
    try {
      final snap = await _db
          .collection('votes')
          .where('positionId', isEqualTo: positionId)
          .get();

      final counts = <String, int>{};
      for (final doc in snap.docs) {
        final cid = doc.data()['candidateId'] as String;
        counts[cid] = (counts[cid] ?? 0) + 1;
      }
      return counts;
    } catch (e) {
      return {};
    }
  }

  // ─── Statistics ─────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getElectionStats(String electionId) async {
    try {
      final votes = await getVotesForElection(electionId);
      final positions = await getPositions(electionId);
      final candidates = await getCandidatesByElection(electionId);

      final uniqueVoters = votes.map((v) => v.userId).toSet();
      
      // Calculate eligible voters
      final usersSnap = await _db.collection('users').where('role', isEqualTo: 'student').count().get();
      final totalEligible = usersSnap.count ?? 0;
      
      final turnoutPercentage = totalEligible > 0 ? (uniqueVoters.length / totalEligible * 100) : 0.0;

      return {
        'totalVotes': votes.length,
        'uniqueVoters': uniqueVoters.length,
        'totalPositions': positions.length,
        'totalCandidates': candidates.length,
        'totalEligibleVoters': totalEligible,
        'turnoutPercentage': turnoutPercentage,
      };
    } catch (e) {
      return {};
    }
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────────

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    if (value) _error = null;
    notifyListeners();
  }
}
