// lib/data/models/user_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    required super.name,
    required super.email,
    super.avatarUrl,
    super.phone,
    required super.role,
    required super.walletBalance,
    required super.rating,
    required super.reviewCount,
    super.fcmToken,
    super.stripeCustomerId,
    required super.createdAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      avatarUrl: data['avatarUrl'],
      phone: data['phone'],
      role: _roleFromString(data['role'] ?? 'bidder'),
      walletBalance: (data['walletBalance'] ?? 0.0).toDouble(),
      rating: (data['rating'] ?? 0.0).toDouble(),
      reviewCount: data['reviewCount'] ?? 0,
      fcmToken: data['fcmToken'],
      stripeCustomerId: data['stripeCustomerId'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'email': email,
    'avatarUrl': avatarUrl,
    'phone': phone,
    'role': role.name,
    'walletBalance': walletBalance,
    'rating': rating,
    'reviewCount': reviewCount,
    'fcmToken': fcmToken,
    'stripeCustomerId': stripeCustomerId,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  static UserRole _roleFromString(String role) {
    switch (role) {
      case 'seller': return UserRole.seller;
      case 'admin': return UserRole.admin;
      default: return UserRole.bidder;
    }
  }
}
