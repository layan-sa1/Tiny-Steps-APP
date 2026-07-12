import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/habit_model.dart';
import 'package:flutter/material.dart';
import '../models/admin_user.dart';


class FirestoreService {
  FirestoreService._();
  static final instance = FirestoreService._();

  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  // ------------ users ------------

  Future<String?> getUserRole(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();

    if (!doc.exists) return null;

    final data = doc.data() as Map<String, dynamic>;

    // لو isAdmin = true نرجع 'admin'، غير كذا 'user'
    if (data['isAdmin'] == true) {
      return 'admin';
    } else {
      return 'user';
    }
  }

  Stream<List<AdminUser>> adminUsersStream() {
    return _db.collection('users').snapshots().map(
          (snapshot) {
        return snapshot.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;

          return AdminUser(
            id: doc.id,
            name: data['username'] ?? 'Unknown',
            email: data['email'] ?? '',
            role: data['isAdmin'] == true ? 'admin' : 'user',
            status: 'active',               // لاحقاً ممكن تضيفيها للداتابيس
            habits: 0,                      // تبين نحسب عدد العادات الحقيقي لكل يوزر؟
            points: data['totalPoints'] ?? 0,
            joinedDate: data['registrationDate']?.toString() ?? '',
            lastActive: 'Active recently',  // تحسين قادم
            profileColor: const Color(0xFF60A5FA),
          );
        }).toList();
      },
    );
  }


  Future<void> createUserDocumentIfNeeded({
    required User firebaseUser,
    required String username,
  }) async {
    final usersRef = _db.collection('users').doc(firebaseUser.uid);
    final snapshot = await usersRef.get();

    if (!snapshot.exists) {
      await usersRef.set({
        'email': firebaseUser.email,
        'username': username,
        'isAdmin': false,

        'totalPoints': 0,
        'registrationDate': DateTime.now(),
      });
    }
  }


  // ------------ habits ------------

  CollectionReference _habitsRef(String uid) =>
      _db.collection('users').doc(uid).collection('habits');

  Future<void> addHabit(Habit habit) async {
    final uid = _auth.currentUser!.uid;
    await _habitsRef(uid).doc(habit.id).set(habit.toMap());
  }

  Stream<List<Habit>> habitsStream() {
    final uid = _auth.currentUser!.uid;
    return _habitsRef(uid).snapshots().map(
          (snapshot) {
        return snapshot.docs
            .map((doc) => Habit.fromDoc(doc))
            .toList();
      },
    );
  }
}
