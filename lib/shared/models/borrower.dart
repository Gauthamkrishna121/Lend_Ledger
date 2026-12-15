import 'package:decimal/decimal.dart';

enum BorrowerStatus { active, inactive }

class Borrower {
  const Borrower({
    required this.borrowerId,
    required this.fullName,
    required this.phoneNumber,
    this.address,
    this.email,
    this.notes,
    required this.status,
    required this.activeLoanCount,
    required this.outstandingBalance,
    required this.createdAt,
  });

  final String borrowerId;
  final String fullName;
  final String phoneNumber;
  final String? address;
  final String? email;
  final String? notes;
  final BorrowerStatus status;
  final int activeLoanCount;
  final Decimal outstandingBalance;
  final DateTime createdAt;
}
