import 'package:flutter/foundation.dart';
import 'package:studyfuel/features/auth/user_role.dart';

/// The `User` resource from the auth API.
@immutable
class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.emailVerified,
    required this.createdAt,
    this.phone,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as int,
    name: json['name'] as String,
    email: json['email'] as String,
    phone: json['phone'] as String?,
    role: UserRole.values.byName(json['role'] as String),
    emailVerified: json['email_verified'] as bool,
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  final int id;
  final String name;
  final String email;

  /// E.164, or null (admin-created accounts may have none).
  final String? phone;
  final UserRole role;
  final bool emailVerified;
  final DateTime createdAt;

  /// Only students must verify their email before using the app.
  bool get needsEmailVerification => role == UserRole.student && !emailVerified;

  User copyWith({bool? emailVerified}) => User(
    id: id,
    name: name,
    email: email,
    phone: phone,
    role: role,
    emailVerified: emailVerified ?? this.emailVerified,
    createdAt: createdAt,
  );

  @override
  bool operator ==(Object other) =>
      other is User &&
      other.id == id &&
      other.name == name &&
      other.email == email &&
      other.phone == phone &&
      other.role == role &&
      other.emailVerified == emailVerified &&
      other.createdAt == createdAt;

  @override
  int get hashCode =>
      Object.hash(id, name, email, phone, role, emailVerified, createdAt);
}
