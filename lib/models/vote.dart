class Vote {
  final String id;
  final String userId;
  final String candidateId;
  final String positionId;
  final String electionId;
  final DateTime timestamp;

  Vote({
    required this.id,
    required this.userId,
    required this.candidateId,
    required this.positionId,
    required this.electionId,
    required this.timestamp,
  });

  factory Vote.fromMap(String id, Map<String, dynamic> data) {
    return Vote(
      id: id,
      userId: data['userId'] as String? ?? '',
      candidateId: data['candidateId'] as String? ?? '',
      positionId: data['positionId'] as String? ?? '',
      electionId: data['electionId'] as String? ?? '',
      timestamp: data['timestamp'] != null
          ? (data['timestamp'] as dynamic).toDate() as DateTime
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'candidateId': candidateId,
      'positionId': positionId,
      'electionId': electionId,
      'timestamp': timestamp,
    };
  }
}
