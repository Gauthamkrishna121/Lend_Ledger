import 'package:decimal/decimal.dart';

enum TransactionType { disbursement, repayment }

class TransactionItem {
  const TransactionItem({
    required this.transactionId,
    required this.loanId,
    required this.borrowerId,
    required this.borrowerName,
    required this.type,
    required this.amount,
    required this.principalComponent,
    required this.interestComponent,
    required this.paymentMethod,
    required this.transactionDate,
  });

  final String transactionId;
  final String loanId;
  final String borrowerId;
  final String borrowerName;
  final TransactionType type;
  final Decimal amount;
  final Decimal principalComponent;
  final Decimal interestComponent;
  final String paymentMethod;
  final DateTime transactionDate;
}
