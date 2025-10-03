// lib/features/auth/model/app_user.dart
class AppUser {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String? category;
  final double? averageRating;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.category,
    this.averageRating,
  });

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role,
        'category': category,
        'averageRating': averageRating,
      };

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
        uid: map['uid'] ?? '',
        name: map['name'] ?? '',
        email: map['email'] ?? '',
        phone: map['phone'] ?? '',
        role: map['role'] ?? 'cliente',
        category: map['category'],
        averageRating: (map['averageRating'] as num?)?.toDouble(),
      );
}
