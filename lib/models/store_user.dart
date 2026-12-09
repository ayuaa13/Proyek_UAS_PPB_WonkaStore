class StoreUser {
  const StoreUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.createdAt,
    this.profilePhoto,
  });

  final int id;
  final String name;
  final String email;
  final String role;
  final DateTime createdAt;
  /// Base64 foto profil agar dapat dipakai di Android maupun Chrome tanpa path file sementara.
  final String? profilePhoto;

  bool get isAdmin => role == 'admin';

  factory StoreUser.fromMap(Map<String, Object?> map) => StoreUser(
        id: map['id'] as int,
        name: map['name'] as String,
        email: map['email'] as String,
        role: map['role'] as String,
        createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
        profilePhoto: map['profile_photo'] as String?,
      );
}
