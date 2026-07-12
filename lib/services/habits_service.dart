import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/habit_model.dart';

class HabitsService {
  HabitsService._();
  static final HabitsService instance = HabitsService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No logged in user');
    }
    return user.uid;
  }

  /// ستريم يرجّع عادات المستخدم الحالي من Firestore
  Stream<List<Habit>> userHabitsStream() {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('habits')
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;

        // نحول داتا Firestore إلى كائن Habit من الموديل الموجود عندك
        return Habit(
          id: doc.id,
          name: data['name'] ?? '',
          category: data['category'] ?? 'General',
          // مؤقتاً نخلي أيقونة/لون ثابتين إلى أن نخزنهم في الداتا
          icon: Icons.check_circle,
          color: const Color(0xFF60A5FA),
          streak: (data['streak'] ?? 0) as int,
          points: (data['points'] ?? 5) as int,
          completedToday: (data['completedToday'] ?? false) as bool,
        );
      }).toList();
    });
  }

  /// إضافة عادة جديدة للمستخدم الحالي
  Future<void> addHabit({
    required String title,
    required String category,
    int points = 5,
  }) async {
    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('habits')
        .add({
      'name': title,
      'category': category,
      'streak': 0,
      'points': points,
      'completedToday': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// تحديث حالة الإكمال لليوم
  Future<void> toggleHabitCompletedToday(String habitId, bool newValue) async {
    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('habits')
        .doc(habitId)
        .update({
      'completedToday': newValue,
    });
  }
}
