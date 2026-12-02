import 'package:studyfuel/features/auth/data/user.dart';
import 'package:studyfuel/features/auth/user_role.dart';

const avatarUrl = 'http://test/avatars/9f1c.jpg';

/// User resource JSON per docs/api/profile-v1.md.
Map<String, dynamic> profileUserJson({String? avatar}) => {
  'id': 12,
  'name': 'Aina Rahman',
  'email': 'aina@student.example.edu',
  'phone': '+60123456789',
  'role': 'student',
  'email_verified': true,
  'created_at': '2026-11-28T10:00:00Z',
  'avatar_url': avatar,
};

/// `GET /me/stats` body.
Map<String, dynamic> statsJson({int orders = 7}) => {
  'data': {
    'orders_collected': orders,
    // Mid-month so every time zone reads Nov 2026.
    'member_since': '2026-11-15T10:00:00+08:00',
  },
};

/// A verified student; [avatar] null means no photo.
User profileUser({
  String name = 'Aina Rahman',
  String? phone = '+60123456789',
  String? avatar,
}) => User(
  id: 12,
  name: name,
  email: 'aina@student.example.edu',
  phone: phone,
  role: UserRole.student,
  emailVerified: true,
  createdAt: DateTime.utc(2026, 11, 28, 10),
  avatarUrl: avatar,
);
