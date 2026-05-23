import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/bid_entity.dart';

class BidModel extends BidEntity {
  const BidModel({
    required super.bidId,
    required super.auctionId,
    required super.bidderId,
    required super.bidderName,
    required super.amount,
    required super.timestamp,
    required super.isAutoBid,
  });

  factory BidModel.fromFirestore(DocumentSnapshot doc, String auctionId) {
    final d = doc.data() as Map<String, dynamic>;
    return BidModel(
      bidId: doc.id,
      auctionId: auctionId,
      bidderId: d['bidderId'] ?? '',
      bidderName: d['bidderName'] ?? '',
      amount: (d['amount'] ?? 0.0).toDouble(),
      timestamp: (d['timestamp'] as Timestamp).toDate(),
      isAutoBid: d['isAutoBid'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'bidderId': bidderId,
    'bidderName': bidderName,
    'amount': amount,
    'timestamp': Timestamp.fromDate(timestamp),
    'isAutoBid': isAutoBid,
  };
}
