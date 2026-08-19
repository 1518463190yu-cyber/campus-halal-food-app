/// firebase_service.dart
/// Centralized Firebase initialization and configuration.
/// Handles Firebase core, Firestore, Auth, Messaging, and Storage setup.

import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseService {
  FirebaseService._();
  static final FirebaseService _instance = FirebaseService._();
  factory FirebaseService() => _instance;

  // Firebase instances
  static late FirebaseFirestore _firestore;
  static late FirebaseAuth _auth;
  static late FirebaseMessaging _messaging;
  static late FirebaseStorage _storage;

  static bool _initialized = false;

  // ---------------------------------------------------------------------------
  // Initialization
  // ---------------------------------------------------------------------------
  static Future<void> initialize() async {
    if (_initialized) return;

    // Configure Firestore persistence and settings
    await Firebase.initializeApp();

    _firestore = FirebaseFirestore.instance;
    _auth = FirebaseAuth.instance;
    _messaging = FirebaseMessaging.instance;
    _storage = FirebaseStorage.instance;

    // Firestore settings
    _firestore.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );

    // Enable offline persistence
    _firestore.enablePersistence(const PersistenceSettings(
      synchronizeTabs: true,
    )).catchError((e) {
      // Persistence may fail on web; ignore gracefully
    });

    _initialized = true;
  }

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------
  static FirebaseFirestore get firestore => _firestore;
  static FirebaseAuth get auth => _auth;
  static FirebaseMessaging get messaging => _messaging;
  static FirebaseStorage get storage => _storage;

  // ---------------------------------------------------------------------------
  // Firestore Collection References
  // ---------------------------------------------------------------------------
  static CollectionReference get usersRef =>
      _firestore.collection('users');
  static CollectionReference get stallsRef =>
      _firestore.collection('stalls');
  static CollectionReference get foodItemsRef =>
      _firestore.collection('food_items');
  static CollectionReference get ordersRef =>
      _firestore.collection('orders');
  static CollectionReference get couponsRef =>
      _firestore.collection('coupons');
  static CollectionReference get bannersRef =>
      _firestore.collection('banners');
  static CollectionReference get categoriesRef =>
      _firestore.collection('categories');
  static CollectionReference get userCouponsRef =>
      _firestore.collection('user_coupons');
  static CollectionReference get reviewsRef =>
      _firestore.collection('reviews');
  static CollectionReference get notificationsRef =>
      _firestore.collection('notifications');

  // ---------------------------------------------------------------------------
  // Batch & Transaction helpers
  // ---------------------------------------------------------------------------
  static WriteBatch batch() => _firestore.batch();

  static Future<T> runTransaction<T>(
      TransactionHandler<T> transactionHandler) {
    return _firestore.runTransaction(transactionHandler);
  }

  // ---------------------------------------------------------------------------
  // Timestamp
  // ---------------------------------------------------------------------------
  static FieldValue serverTimestamp() => FieldValue.serverTimestamp();
}
