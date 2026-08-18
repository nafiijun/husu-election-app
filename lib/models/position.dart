class Position {
  final String id;
  final String electionId;
  final String title;
  final int maxVotes;
  final DateTime createdAt;

  Position({
    required this.id,
    required this.electionId,
    required this.title,
    required this.maxVotes,
    required this.createdAt,
  });

  factory Position.fromMap(String id, Map<String, dynamic> data) {
    return Position(
      id: id,
      electionId: data['electionId'] as String? ?? '',
      title: data['title'] as String? ?? '',
      maxVotes: data['maxVotes'] as int? ?? 1,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as dynamic).toDate() as DateTime
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'electionId': electionId,
      'title': title,
      'maxVotes': maxVotes,
      'createdAt': createdAt,
    };
  }
}
