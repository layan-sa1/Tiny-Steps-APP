import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Habit {
  final String id;
  final String name;
  final String category;
  final IconData icon;
  final Color color;
  int streak;
  int points;
  bool completedToday;
  final List<int> dailyCompletion;

  Habit({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.color,
    this.streak = 0,
    this.points = 0,
    this.completedToday = false,
    List<int>? dailyCompletion,
  }) : dailyCompletion = dailyCompletion ?? [0, 1, 2, 1, 0, 2, 1];

  // ----------------------------------------
  // 🔵 تحويل الـ Habit إلى Map للتخزين في Firestore
  // ----------------------------------------
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'streak': streak,
      'points': points,
      'completedToday': completedToday,
      'dailyCompletion': dailyCompletion,
      'iconCode': icon.codePoint,
      'colorValue': color.value,
    };
  }

  // ----------------------------------------
  // 🔵 تحويل الداتا القادمة من Firestore إلى Habit object
  // ----------------------------------------
  factory Habit.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Habit(
      id: doc.id,
      name: data['name'] ?? '',
      category: data['category'] ?? '',
      icon: IconData(
        data['iconCode'] ?? Icons.star.codePoint,
        fontFamily: 'MaterialIcons',
      ),
      color: Color(data['colorValue'] ?? Colors.blue.value),
      streak: (data['streak'] ?? 0) as int,
      points: (data['points'] ?? 0) as int,
      completedToday: data['completedToday'] ?? false,
      dailyCompletion: List<int>.from(data['dailyCompletion'] ?? []),
    );
  }
}
