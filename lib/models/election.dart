class Election {
  final String id;
  final String title;
  final String description;
  final String status; // 'draft', 'active', 'closed', 'published'
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime createdAt;

  Election({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.startDate,
    this.endDate,
    required this.createdAt,
  });

  factory Election.fromMap(String id, Map<String, dynamic> data) {
    return Election(
      id: id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      status: data['status'] as String? ?? 'draft',
      startDate: data['startDate'] != null
          ? (data['startDate'] as dynamic).toDate() as DateTime
          : DateTime.now(),
      endDate: data['endDate'] != null
          ? (data['endDate'] as dynamic).toDate() as DateTime
          : null,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as dynamic).toDate() as DateTime
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'status': status,
      'startDate': startDate,
      'endDate': endDate,
      'createdAt': createdAt,
    };
  }

  bool get isActive => status == 'active';
  bool get isPublished => status == 'published';
  bool get isDraft => status == 'draft';
  bool get isClosed => status == 'closed';

  /// Returns a copy with updated fields.
  Election copyWith({
    String? title,
    String? description,
    String? status,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return Election(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt,
    );
  }
}
