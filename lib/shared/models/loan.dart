import 'package:decimal/decimal.dart';

enum LoanStatus { active, overdue, closed }

class Loan {
  const Loan({
    required this.loanId,
    required this.borrowerId,
    required this.borrowerName,
    required this.principalAmount,
    required this.outstandingPrincipal,
    required this.interestRate,
    required this.interestPeriod,
    required this.accruedInterest,
    required this.interestCollected,
    required this.startDate,
    required this.dueDate,
    required this.status,
  });

  final String loanId;
  final String borrowerId;
  final String borrowerName;
  final Decimal principalAmount;
  final Decimal outstandingPrincipal;
  final Decimal interestRate;
  final String interestPeriod;
  final Decimal accruedInterest;
  final Decimal interestCollected;
  final DateTime startDate;
  final DateTime dueDate;
  final LoanStatus status;

  Decimal get totalDue =>
      outstandingPrincipal + (accruedInterest - interestCollected);
}
