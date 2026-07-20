import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/lost_item.dart';
import '../models/found_item.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ============ COLLECTION REFERENCES ============
  CollectionReference get _lostItems => _firestore.collection('lost_items');
  CollectionReference get _foundItems => _firestore.collection('found_items');
  CollectionReference get _users => _firestore.collection('users');
  CollectionReference get _notifications =>
      _firestore.collection('notifications');

  // ============ LOST ITEM OPERATIONS ============

  /// Add a lost item
  Future<String> addLostItem(LostItem item) async {
    try {
      DocumentReference docRef = await _lostItems.add(item.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add lost item: $e');
    }
  }

  /// Get all lost items with real-time updates
  Stream<List<LostItem>> getLostItems() {
    return _lostItems.orderBy('createdAt', descending: true).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        return LostItem.fromFirestore(
          doc as DocumentSnapshot<Map<String, dynamic>>,
        );
      }).toList();
    });
  }

  /// Get lost items by status
  Stream<List<LostItem>> getLostItemsByStatus(String status) {
    return _lostItems
        .where('status', isEqualTo: status)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return LostItem.fromFirestore(
              doc as DocumentSnapshot<Map<String, dynamic>>,
            );
          }).toList();
        });
  }

  /// Get lost items by user
  Stream<List<LostItem>> getLostItemsByUser(String userId) {
    return _lostItems
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return LostItem.fromFirestore(
              doc as DocumentSnapshot<Map<String, dynamic>>,
            );
          }).toList();
        });
  }

  /// Update lost item status
  Future<void> updateLostItemStatus(String itemId, String newStatus) async {
    try {
      await _lostItems.doc(itemId).update({
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update status: $e');
    }
  }

  /// Update lost item
  Future<void> updateLostItem(String itemId, Map<String, dynamic> data) async {
    try {
      await _lostItems.doc(itemId).update(data);
    } catch (e) {
      throw Exception('Failed to update item: $e');
    }
  }

  /// Delete lost item
  Future<void> deleteLostItem(String itemId) async {
    try {
      await _lostItems.doc(itemId).delete();
    } catch (e) {
      throw Exception('Failed to delete item: $e');
    }
  }

  /// Get single lost item
  Future<LostItem> getLostItem(String itemId) async {
    try {
      DocumentSnapshot doc = await _lostItems.doc(itemId).get();
      if (doc.exists) {
        return LostItem.fromFirestore(
          doc as DocumentSnapshot<Map<String, dynamic>>,
        );
      } else {
        throw Exception('Item not found');
      }
    } catch (e) {
      throw Exception('Failed to get item: $e');
    }
  }

  // ============ FOUND ITEM OPERATIONS ============

  /// Add a found item
  Future<String> addFoundItem(FoundItem item) async {
    try {
      DocumentReference docRef = await _foundItems.add(item.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add found item: $e');
    }
  }

  /// Get all found items with real-time updates
  Stream<List<FoundItem>> getFoundItems() {
    return _foundItems.orderBy('createdAt', descending: true).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        return FoundItem.fromFirestore(
          doc as DocumentSnapshot<Map<String, dynamic>>,
        );
      }).toList();
    });
  }

  /// Get found items by status
  Stream<List<FoundItem>> getFoundItemsByStatus(String status) {
    return _foundItems
        .where('status', isEqualTo: status)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return FoundItem.fromFirestore(
              doc as DocumentSnapshot<Map<String, dynamic>>,
            );
          }).toList();
        });
  }

  /// Get found items by user
  Stream<List<FoundItem>> getFoundItemsByUser(String userId) {
    return _foundItems
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return FoundItem.fromFirestore(
              doc as DocumentSnapshot<Map<String, dynamic>>,
            );
          }).toList();
        });
  }

  /// Update found item status
  Future<void> updateFoundItemStatus(String itemId, String newStatus) async {
    try {
      await _foundItems.doc(itemId).update({
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update status: $e');
    }
  }

  /// Get single found item
  Future<FoundItem> getFoundItem(String itemId) async {
    try {
      DocumentSnapshot doc = await _foundItems.doc(itemId).get();
      if (doc.exists) {
        return FoundItem.fromFirestore(
          doc as DocumentSnapshot<Map<String, dynamic>>,
        );
      } else {
        throw Exception('Item not found');
      }
    } catch (e) {
      throw Exception('Failed to get item: $e');
    }
  }

  /// Delete found item
  Future<void> deleteFoundItem(String itemId) async {
    try {
      await _foundItems.doc(itemId).delete();
    } catch (e) {
      throw Exception('Failed to delete found item: $e');
    }
  }

  // ============ SEARCH FUNCTIONALITY ============

  /// Search lost items by title
  Stream<List<LostItem>> searchLostItems(String query) {
    if (query.isEmpty) {
      return getLostItems();
    }
    return _lostItems
        .where('title', isGreaterThanOrEqualTo: query)
        .where('title', isLessThanOrEqualTo: query + '\uf8ff')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return LostItem.fromFirestore(
              doc as DocumentSnapshot<Map<String, dynamic>>,
            );
          }).toList();
        });
  }

  /// Search found items by title
  Stream<List<FoundItem>> searchFoundItems(String query) {
    if (query.isEmpty) {
      return getFoundItems();
    }
    return _foundItems
        .where('title', isGreaterThanOrEqualTo: query)
        .where('title', isLessThanOrEqualTo: query + '\uf8ff')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return FoundItem.fromFirestore(
              doc as DocumentSnapshot<Map<String, dynamic>>,
            );
          }).toList();
        });
  }

  // ============ NOTIFICATION OPERATIONS ============

  /// Add notification
  Future<void> addNotification({
    required String userId,
    required String title,
    required String message,
    String? itemId,
    String? type,
  }) async {
    await _notifications.add({
      'userId': userId,
      'title': title,
      'message': message,
      'itemId': itemId,
      'type': type ?? 'general',
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Get user's notifications
  /// Get user's notifications
  Stream<QuerySnapshot> getNotifications(String userId) {
    // Remove orderBy to avoid index requirement
    return _notifications
        .where('userId', isEqualTo: userId)
        // Remove .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Mark notification as read
  Future<void> markNotificationAsRead(String notificationId) async {
    await _notifications.doc(notificationId).update({'isRead': true});
  }

  /// Get unread notification count
  Stream<int> getUnreadNotificationCount(String userId) {
    return _notifications
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  /// Send notification (alias for addNotification)
  Future<void> sendNotification({
    required String userId,
    required String title,
    required String message,
    String? itemId,
    String? type,
  }) async {
    try {
      await addNotification(
        userId: userId,
        title: title,
        message: message,
        itemId: itemId,
        type: type,
      );
    } catch (e) {
      print('❌ Failed to send notification: $e');
    }
  }

  // ============ USER OPERATIONS ============

  /// Get user data
  Future<DocumentSnapshot> getUserData(String userId) {
    return _users.doc(userId).get();
  }

  /// Update user data
  Future<void> updateUserData(String userId, Map<String, dynamic> data) async {
    await _users.doc(userId).update(data);
  }

  /// Create user profile (SINGLE VERSION - KEEP THIS ONE)
  Future<void> createUserProfile(UserModel user) async {
    await _users.doc(user.uid).set(user.toMap());
  }

  /// Get current user profile
  Future<UserModel?> getCurrentUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _users.doc(user.uid).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data() as Map<String, dynamic>);
  }

  /// Get user profile by userId
  Future<UserModel?> getUserProfile(String userId) async {
    try {
      DocumentSnapshot doc = await _users.doc(userId).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('❌ Failed to get user profile: $e');
      return null;
    }
  }

  /// Current logged-in user's UID
  String? get currentUserId => _auth.currentUser?.uid;
}
