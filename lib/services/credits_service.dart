import 'dart:core';

import 'package:hive/hive.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:learnova/constants.dart';

class CreditsService {
  static String get _currentUid {
    final uid = kUseFirebase ? FirebaseAuth.instance.currentUser?.uid : "fake_uid";
    if (uid == null) {
      throw StateError(
          'Cannot access CreditService: User is not authenticated.');
    }
    return uid;
  }

  static String get _boxName {
    return 'creditsBox_$_currentUid';
  }

  static const String _creditsKey = "credits";

  static Future<void> init() async {
    final box = await Hive.openBox<int>(_boxName);
    if (!box.containsKey(_creditsKey)) {
      await CreditsService.syncCredits();
    }
  }

  /// Sync credits from server
  static Future<void> syncCredits() async {
    final box = await Hive.openBox<int>(_boxName);
    final user = kUseFirebase ? FirebaseAuth.instance.currentUser : null;
    if (user != null) {
      final firestore = FirebaseFirestore.instance;
      final document = await firestore.collection('users').doc(user.uid).get();
      if (document.exists) {
        final data = document.data() as Map<String, dynamic>;
        await box.put(_creditsKey, data['credits'] as int);
      }
      return;
    }
    await box.put(_creditsKey, 99999999);
  }

  /// Get the current credit amount from local Hive cache
  static Future<int> getCredits() async {
    final box = await Hive.openBox<int>(_boxName);
    return box.get(_creditsKey, defaultValue: 0)!;
  }

  /// Update local credits (overwrite)
  static Future<void> updateCredits(int newAmount) async {
    final box = await Hive.openBox<int>(_boxName);
    await box.put(_creditsKey, newAmount);
  }

  /// Increment local credits
  static Future<void> addCredits(int amount) async {
    final box = await Hive.openBox<int>(_boxName);
    final current = box.get(_creditsKey, defaultValue: 0)!;
    await box.put(_creditsKey, current + amount);
  }

  /// Decrement local credits
  static Future<void> subtractCredits(int amount) async {
    final box = await Hive.openBox<int>(_boxName);
    final current = box.get(_creditsKey, defaultValue: 0)!;
    final updated = current - amount;
    await box.put(_creditsKey, updated < 0 ? 0 : updated);
  }

  static Stream<int> watchCredits() async* {
    final box = await Hive.openBox<int>(_boxName);

    // Yield the initial value immediately
    yield box.get(_creditsKey, defaultValue: 0)!;

    // Listen for future changes to the credits key
    yield* box.watch(key: _creditsKey).map((event) {
      return event.value ?? 0;
    });
  }
}
