import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String email;
  final String username;
  final bool isAdmin;
  final int totalPoints;
  final DateTime registrationDate;

  AppUser({
    required this.uid,
    required this.email,
    required this.username,
    this.isAdmin = false,
    this.totalPoints = 0,
    required this.registrationDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'username': username,
      'isAdmin': isAdmin,
      'totalPoints': totalPoints,
      'registrationDate': registrationDate,
    };
  }

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    return AppUser(
      uid: uid,
      email: map['email'] ?? '',
      username: map['username'] ?? '',
      isAdmin: map['isAdmin'] ?? false,
      totalPoints: (map['totalPoints'] ?? 0) as int,
      registrationDate:
      (map['registrationDate'] as Timestamp).toDate(),
    );
  }
}
