import 'package:cloud_firestore/cloud_firestore.dart';

class FoundItem {
  final String id;
  final String title;
  final String description;
  final String category;
  final String location;
  final DateTime date;
  final String imageUrl;
  final String? imageBase64; // ← NEW
  final String userId;
  final String userEmail;
  final String status;
  final DateTime createdAt;
  final DateTime? updatedAt;

  FoundItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.date,
    required this.imageUrl,
    this.imageBase64, // ← NEW
    required this.userId,
    required this.userEmail,
    required this.status,
    required this.createdAt,
    this.updatedAt,
  });

  factory FoundItem.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return FoundItem(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      location: data['location'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      imageUrl: data['imageUrl'] ?? '',
      imageBase64: data['imageBase64'], // ← NEW
      userId: data['userId'] ?? '',
      userEmail: data['userEmail'] ?? '',
      status: data['status'] ?? 'Found',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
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
      'imageBase64': imageBase64, // ← NEW
      'userId': userId,
      'userEmail': userEmail,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  FoundItem copyWith({
    String? title,
    String? description,
    String? category,
    String? location,
    DateTime? date,
    String? imageUrl,
    String? imageBase64,
    String? userId,
    String? userEmail,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FoundItem(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      date: date ?? this.date,
      imageUrl: imageUrl ?? this.imageUrl,
      imageBase64: imageBase64 ?? this.imageBase64,
      userId: userId ?? this.userId,
      userEmail: userEmail ?? this.userEmail,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
