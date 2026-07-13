import 'package:cloud_firestore/cloud_firestore.dart';

class LostItem {
  final String id;
  final String title;
  final String description;
  final String category;
  final String location;
  final DateTime date;
  final String imageUrl;
  final String? imageBase64;
  final String userId;
  final String userEmail; // ← ADDED
  final String status;
  final DateTime createdAt;

  LostItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.date,
    required this.imageUrl,
    this.imageBase64,
    required this.userId,
    required this.userEmail, // ← ADDED
    required this.status,
    required this.createdAt,
  });

  factory LostItem.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return LostItem(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      location: data['location'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      imageUrl: data['imageUrl'] ?? '',
      imageBase64: data['imageBase64'],
      userId: data['userId'] ?? '',
      userEmail: data['userEmail'] ?? '', // ← ADDED
      status: data['status'] ?? 'Lost',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      'date': Timestamp.fromDate(date),
      'imageUrl': imageUrl,
      'imageBase64': imageBase64,
      'userId': userId,
      'userEmail': userEmail, // ← ADDED
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  LostItem copyWith({
    String? title,
    String? description,
    String? category,
    String? location,
    DateTime? date,
    String? imageUrl,
    String? imageBase64,
    String? userId,
    String? userEmail, // ← ADDED
    String? status,
    DateTime? createdAt,
  }) {
    return LostItem(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      date: date ?? this.date,
      imageUrl: imageUrl ?? this.imageUrl,
      imageBase64: imageBase64 ?? this.imageBase64,
      userId: userId ?? this.userId,
      userEmail: userEmail ?? this.userEmail, // ← ADDED
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
