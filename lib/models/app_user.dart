enum UserRole {
  client('CLIENT', 'Client'),
  admin('ADMIN', 'Admin');

  const UserRole(this.wireValue, this.label);
  final String wireValue;
  final String label;

  static UserRole fromString(String? value) {
    if (value?.toUpperCase() == 'ADMIN') return UserRole.admin;
    return UserRole.client;
  }
}

/// Firestore document model for `/users/{uid}`.
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.status = 'ACTIVE',
    this.createdAt,
  });

  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final String status;
  final DateTime? createdAt;

  bool get isAdmin => role == UserRole.admin;

  AppUser copyWith({
    String? name,
    String? email,
    UserRole? role,
    String? status,
  }) {
    return AppUser(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role.wireValue,
      'status': status,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }

  factory AppUser.fromMap(String uid, Map<String, dynamic> data) {
    DateTime? parsedCreated;
    final rawCreated = data['createdAt'];
    if (rawCreated is String) {
      parsedCreated = DateTime.tryParse(rawCreated);
    }
    return AppUser(
      uid: uid,
      name: (data['name'] as String?)?.trim().isNotEmpty == true
          ? (data['name'] as String).trim()
          : 'Aurelia Member',
      email: (data['email'] as String?)?.trim() ?? '',
      role: UserRole.fromString(data['role'] as String?),
      status: (data['status'] as String?) ?? 'ACTIVE',
      createdAt: parsedCreated,
    );
  }
}
