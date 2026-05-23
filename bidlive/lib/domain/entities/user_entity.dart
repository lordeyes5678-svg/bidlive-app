// lib/domain/entities/user_entity.dart

import 'package:equatable/equatable.dart';

enum UserRole { bidder, seller, admin }

class UserEntity extends Equatable {
  final String uid;
  final String name;
  final String email;
  final String? avatarUrl;
  final String? phone;
  final UserRole role;
  final double walletBalance;
  final double rating;
  final int reviewCount;
  final String? fcmToken;
  final String? stripeCustomerId;
  final DateTime createdAt;

  const UserEntity({
    required this.uid,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.phone,
    required this.role,
    required this.walletBalance,
    required this.rating,
    required this.reviewCount,
    this.fcmToken,
    this.stripeCustomerId,
    required this.createdAt,
  });

  bool get isSeller => role == UserRole.seller || role == UserRole.admin;
  bool get isAdmin => role == UserRole.admin;

  UserEntity copyWith({
    String? name,
    String? avatarUrl,
    String? phone,
    UserRole? role,
    double? walletBalance,
    double? rating,
    int? reviewCount,
    String? fcmToken,
    String? stripeCustomerId,
  }) {
    return UserEntity(
      uid: uid,
      name: name ?? this.name,
      email: email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      walletBalance: walletBalance ?? this.walletBalance,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      fcmToken: fcmToken ?? this.fcmToken,
      stripeCustomerId: stripeCustomerId ?? this.stripeCustomerId,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [uid, name, email, role, walletBalance];
}
