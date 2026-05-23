import 'package:equatable/equatable.dart';

class TransactionEntity extends Equatable {
  final String transactionId;
  final String userId;
  final String type; // e.g. "Top Up", "Bid Hold", "Bid Released", "Won"
  final double amount; // Positive or negative
  final DateTime date;
  final String status; // e.g. "Completed", "Pending"

  const TransactionEntity({
    required this.transactionId,
    required this.userId,
    required this.type,
    required this.amount,
    required this.date,
    required this.status,
  });

  @override
  List<Object?> get props => [transactionId, userId, type, amount, date, status];
}
