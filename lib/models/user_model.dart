import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String fullName;
  final String phone;
  final String address;
  final String email;
  final String profileImage;
  final Timestamp? createdAt;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.phone,
    required this.address,
    required this.email,
    required this.profileImage,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'phone': phone,
      'address': address,
      'email': email,
      'profileImage': profileImage,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      fullName: map['fullName'] ?? '',
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      email: map['email'] ?? '',
      profileImage: map['profileImage'] ?? '',
      createdAt: map['createdAt'],
    );
  }
}