import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../models/models.dart';

class FirebaseRuntimeConfig {
  const FirebaseRuntimeConfig({
    required this.apiKey,
    required this.appId,
    required this.messagingSenderId,
    required this.projectId,
    required this.storageBucket,
    required this.authDomain,
    required this.iosBundleId,
  });

  factory FirebaseRuntimeConfig.fromEnvironment() {
    return const FirebaseRuntimeConfig(
      apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
      appId: String.fromEnvironment('FIREBASE_APP_ID'),
      messagingSenderId: String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
      projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
      storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
      authDomain: String.fromEnvironment('FIREBASE_AUTH_DOMAIN'),
      iosBundleId: String.fromEnvironment('FIREBASE_IOS_BUNDLE_ID'),
    );
  }

  final String apiKey;
  final String appId;
  final String messagingSenderId;
  final String projectId;
  final String storageBucket;
  final String authDomain;
  final String iosBundleId;

  bool get isConfigured =>
      apiKey.isNotEmpty &&
      appId.isNotEmpty &&
      messagingSenderId.isNotEmpty &&
      projectId.isNotEmpty;

  FirebaseOptions get options {
    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
      storageBucket: storageBucket.isEmpty ? null : storageBucket,
      authDomain: authDomain.isEmpty ? null : authDomain,
      iosBundleId: iosBundleId.isEmpty ? null : iosBundleId,
    );
  }
}

class FirebaseService {
  FirebaseService(this.config);

  final FirebaseRuntimeConfig config;
  FirebaseApp? _app;
  FirebaseAuth? _auth;
  FirebaseFirestore? _firestore;
  FirebaseStorage? _storage;
  FirebaseMessaging? _messaging;

  bool get isConfigured => config.isConfigured;
  bool get isReady => _app != null;
  FirebaseAuth? get auth => _auth;
  FirebaseFirestore? get firestore => _firestore;
  FirebaseStorage? get storage => _storage;
  FirebaseMessaging? get messaging => _messaging;

  Future<void> initialize() async {
    if (!isConfigured || _app != null) {
      return;
    }

    try {
      _app = await Firebase.initializeApp(
        name: 'like_a_local',
        options: config.options,
      );
      _auth = FirebaseAuth.instanceFor(app: _app!);
      _firestore = FirebaseFirestore.instanceFor(app: _app!);
      _storage = FirebaseStorage.instanceFor(app: _app!);
      _messaging = FirebaseMessaging.instance;
      await _messaging?.requestPermission();
      FirebaseMessaging.onMessage.listen((message) {
        assert(() {
          debugPrint('[FirebaseMessaging] foreground: ${message.messageId}');
          return true;
        }());
      });
    } catch (error) {
      assert(() {
        debugPrint('[FirebaseService] init failed: $error');
        return true;
      }());
      _app = null;
      _auth = null;
      _firestore = null;
      _storage = null;
      _messaging = null;
    }
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    if (!isReady || _auth == null) {
      return null;
    }
    try {
      await _auth!.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (error) {
      return error.message ?? 'Firebase sign in failed.';
    }
  }

  Future<String?> signUp({
    required String email,
    required String password,
  }) async {
    if (!isReady || _auth == null) {
      return null;
    }
    try {
      await _auth!.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (error) {
      return error.message ?? 'Firebase sign up failed.';
    }
  }

  Future<void> signOut() async {
    await _auth?.signOut();
  }

  Future<void> upsertUserProfile(AppUser user) async {
    final db = _firestore;
    if (db == null) {
      return;
    }
    await db.collection('users').doc(user.id).set(user.toJson());
  }

  Future<void> upsertPlace(Place place) async {
    final db = _firestore;
    if (db == null) {
      return;
    }
    await db.collection('places').doc(place.id).set(place.toJson());
  }

  Future<void> upsertReview(Review review) async {
    final db = _firestore;
    if (db == null) {
      return;
    }
    await db.collection('reviews').doc(review.id).set(review.toJson());
  }

  Future<void> deleteReview(String reviewId) async {
    final db = _firestore;
    if (db == null) {
      return;
    }
    await db.collection('reviews').doc(reviewId).delete();
  }

  Future<void> savePins(List<PinItem> pins, String userId) async {
    final db = _firestore;
    if (db == null) {
      return;
    }
    final batch = db.batch();
    final collection = db.collection('users').doc(userId).collection('pins');
    final snapshot = await collection.get();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    for (final pin in pins.where((item) => item.userId == userId)) {
      batch.set(collection.doc(pin.id), pin.toJson());
    }
    await batch.commit();
  }

  Future<void> saveThreads(List<ChatThread> threads) async {
    final db = _firestore;
    if (db == null) {
      return;
    }
    final batch = db.batch();
    for (final thread in threads) {
      batch.set(db.collection('threads').doc(thread.id), thread.toJson());
    }
    await batch.commit();
  }

  Future<void> saveMessages(List<ChatMessage> messages) async {
    final db = _firestore;
    if (db == null) {
      return;
    }
    final batch = db.batch();
    for (final message in messages) {
      batch.set(db.collection('messages').doc(message.id), message.toJson());
    }
    await batch.commit();
  }

  Future<void> saveNotifications(List<AppNotification> notifications) async {
    final db = _firestore;
    if (db == null) {
      return;
    }
    final batch = db.batch();
    for (final notification in notifications) {
      batch.set(
        db.collection('notifications').doc(notification.id),
        notification.toJson(),
      );
    }
    await batch.commit();
  }

  Future<void> savePremiumEntitlement(
    PremiumEntitlement entitlement,
    String userId,
  ) async {
    final db = _firestore;
    if (db == null) {
      return;
    }
    await db
        .collection('users')
        .doc(userId)
        .collection('meta')
        .doc('premium')
        .set(entitlement.toJson());
  }

  Future<String?> uploadPlaceMedia({
    required String localPath,
    required String placeId,
  }) async {
    final storage = _storage;
    if (storage == null || localPath.isEmpty) {
      return null;
    }

    final file = File(localPath);
    if (!await file.exists()) {
      return null;
    }

    final fileName = file.uri.pathSegments.isEmpty
        ? 'media'
        : file.uri.pathSegments.last;
    final ref = storage.ref().child('places/$placeId/$fileName');
    await ref.putFile(file);
    return ref.getDownloadURL();
  }
}
