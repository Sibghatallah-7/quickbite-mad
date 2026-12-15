import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../firebase_options.dart';

/// Decides whether the app talks to Firebase or runs in offline demo mode.
///
/// Firebase is used when `lib/firebase_options.dart` holds a real project for
/// this platform (web, Android, iOS). On Linux desktop, and in tests, Firebase
/// is not available, so every service keeps its data in memory instead.
class Backend {
  static bool enabled = false;

  static FirebaseFirestore get db => FirebaseFirestore.instance;
  static FirebaseAuth get auth => FirebaseAuth.instance;

  static Future<void> init() async {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      enabled = true;
      debugPrint('QuickBite: connected to Firebase project ${Firebase.app().options.projectId}');
    } catch (e) {
      enabled = false;
      debugPrint('QuickBite: Firebase not available ($e). Running in offline demo mode.');
    }
  }
}
