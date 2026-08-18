class AppUser {
  final String id;
  final String name;
  final String email;
  final String studentId;
  final String role; // 'admin' | 'voter'
  final bool isVerified;
  final String? image;
  final String? bio;
  final String? phone;
  final DateTime createdAt;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.studentId,
    required this.role,
    required this.isVerified,
    this.image,
    this.bio,
    this.phone,
    required this.createdAt,
  });

  factory AppUser.fromMap(String id, Map<String, dynamic> data) {
    return AppUser(
      id: id,
      name: data['name'] as String? ?? 'Unknown',
      email: data['email'] as String? ?? '',
      studentId: data['studentId'] as String? ?? '',
      role: data['role'] as String? ?? 'voter',
      isVerified: data['isVerified'] as bool? ?? false,
      image: data['image'] as String?,
      bio: data['bio'] as String?,
      phone: data['phone'] as String?,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as dynamic).toDate() as DateTime
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'studentId': studentId,
      'role': role,
      'isVerified': isVerified,
      'image': image,
      'bio': bio,
      'phone': phone,
      'createdAt': createdAt,
    };
  }

  String get initial => name.isNotEmpty ? name[0].toUpperCase() : '?';

  bool get isAdmin => role == 'admin';
  bool get isVoter => role == 'voter';
}
