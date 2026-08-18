class Candidate {
  final String id;
  final String positionId;
  final String name;
  final String department;
  final String? photoUrl;
  final String? manifesto;
  final String? campaignLink;
  final DateTime createdAt;

  Candidate({
    required this.id,
    required this.positionId,
    required this.name,
    required this.department,
    this.photoUrl,
    this.manifesto,
    this.campaignLink,
    required this.createdAt,
  });

  factory Candidate.fromMap(String id, Map<String, dynamic> data) {
    return Candidate(
      id: id,
      positionId: data['positionId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      department: data['department'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      manifesto: data['manifesto'] as String?,
      campaignLink: data['campaignLink'] as String?,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as dynamic).toDate() as DateTime
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'positionId': positionId,
      'name': name,
      'department': department,
      'photoUrl': photoUrl,
      'manifesto': manifesto,
      'campaignLink': campaignLink,
      'createdAt': createdAt,
    };
  }

  String get initial => name.isNotEmpty ? name[0].toUpperCase() : '?';
}
