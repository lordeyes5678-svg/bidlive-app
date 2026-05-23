// lib/domain/entities/bid_entity.dart

import 'package:equatable/equatable.dart';

class BidEntity extends Equatable {
  final String bidId;
  final String auctionId;
  final String bidderId;
  final String bidderName; // masked, e.g. "John D***"
  final double amount;
  final DateTime timestamp;
  final bool isAutoBid;

  const BidEntity({
    required this.bidId,
    required this.auctionId,
    required this.bidderId,
    required this.bidderName,
    required this.amount,
    required this.timestamp,
    required this.isAutoBid,
  });

  @override
  List<Object?> get props => [bidId, amount, timestamp];
}

// lib/domain/entities/notification_entity.dart

enum NotificationType { outbid, auctionWon, endingSoon, newAuction, shipped }

class NotificationEntity extends Equatable {
  final String notificationId;
  final String userId;
  final NotificationType type;
  final String title;
  final String subtitle;
  final bool isRead;
  final DateTime timestamp;
  final String? relatedAuctionId;

  const NotificationEntity({
    required this.notificationId,
    required this.userId,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.isRead,
    required this.timestamp,
    this.relatedAuctionId,
  });

  @override
  List<Object?> get props => [notificationId, isRead];
}
