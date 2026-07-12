import 'package:flutter/material.dart';

class AdminUser {
  final String id;
  final String name;
  final String email;
  final String status;      // active / suspended / ...
  final String role;        // admin / user
  final int habits;         // عدد العادات
  final int points;         // النقاط
  final String joinedDate;  // ممكن نخليها DateTime لاحقاً
  final String lastActive;  // نص مثل: "Active 2 hours ago"
  final Color profileColor;

  AdminUser({
    required this.id,
    required this.name,
    required this.email,
    required this.status,
    required this.role,
    required this.habits,
    required this.points,
    required this.joinedDate,
    required this.lastActive,
    required this.profileColor,
  });

  // لو حبيتي تستعمليه مع Map مستقبلاً
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'status': status,
      'role': role,
      'habits': habits,
      'points': points,
      'joinedDate': joinedDate,
      'lastActive': lastActive,
      // profileColor عادة ما نخزّنه كقيمة int (value) في الداتابيس
      'profileColor': profileColor.value,
    };
  }

  factory AdminUser.fromMap(Map<String, dynamic> map, String docId) {
    return AdminUser(
      id: docId,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      status: map['status'] ?? 'active',
      role: map['role'] ?? 'user',
      habits: (map['habits'] ?? 0) as int,
      points: (map['points'] ?? 0) as int,
      joinedDate: map['joinedDate']?.toString() ?? '',
      lastActive: map['lastActive']?.toString() ?? '',
      profileColor: Color((map['profileColor'] ?? 0xFF60A5FA) as int),
    );
  }
}
