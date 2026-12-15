import 'dart:convert';
import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../shared/models/borrower.dart';
import '../../shared/models/loan.dart';
import '../../shared/models/transaction_item.dart';

class LendLedgerState extends ChangeNotifier {
  LendLedgerState({this.baseUrl = 'http://127.0.0.1:8000/api'}) {
    loadFromBackend();
  }

  final String baseUrl;
  final List<Borrower> _borrowers = [];
  final List<Loan> _loans = [];
  final List<TransactionItem> _transactions = [];
  Decimal _totalProfit = Decimal.zero;

  List<Borrower> get borrowers => List.unmodifiable(_borrowers);
  List<Loan> get loans => List.unmodifiable(_loans);
  List<TransactionItem> get transactions => List.unmodifiable(_transactions);
  Decimal get totalProfit => _totalProfit;

  Decimal get totalOutstanding => _loans.fold(
        Decimal.zero,
        (sum, l) => sum + l.outstandingPrincipal,
      );

  Decimal get totalDisbursed => _loans.fold(
        Decimal.zero,
        (sum, l) => sum + l.principalAmount,
      );

  Decimal get totalCollected => _transactions
      .where((t) => t.type == TransactionType.repayment)
      .fold(Decimal.zero, (sum, t) => sum + t.amount);

  int get overdueLoanCount =>
      _loans.where((l) => l.status == LoanStatus.overdue).length;

  Future<void> loadFromBackend() async {
    try {
      final bRes = await http.get(Uri.parse('$baseUrl/borrowers'));
      final lRes = await http.get(Uri.parse('$baseUrl/loans'));
      final dRes = await http.get(Uri.parse('$baseUrl/dashboard'));

      if (bRes.statusCode == 200) {
        final list = jsonDecode(bRes.body) as List<dynamic>;
        _borrowers
          ..clear()
          ..addAll(
            list.map(
              (b) => Borrower(
                borrowerId: b['borrower_id'] as String,
                fullName: b['full_name'] as String,
                phoneNumber: b['phone_number'] as String,
                address: b['address'] as String?,
                email: b['email'] as String?,
                notes: b['notes'] as String?,
                status: (b['status'] == 'inactive')
                    ? BorrowerStatus.inactive
                    : BorrowerStatus.active,
                activeLoanCount: 0,
                outstandingBalance: Decimal.zero,
                createdAt: DateTime.tryParse(b['created_at'] ?? '') ??
                    DateTime.now(),
              ),
            ),
          );
      }

      if (lRes.statusCode == 200) {
        final list = jsonDecode(lRes.body) as List<dynamic>;
        _loans
          ..clear()
          ..addAll(
            list.map((l) {
              final bId = l['borrower_id'] as String;
              final bName = _borrowers
                  .where((b) => b.borrowerId == bId)
                  .map((b) => b.fullName)
                  .firstOrNull ??
                  bId;
              return Loan(
                loanId: l['loan_id'] as String,
                borrowerId: bId,
                borrowerName: bName,
                principalAmount:
                    Decimal.parse('${l['principal_amount']}'),
                outstandingPrincipal:
                    Decimal.parse('${l['outstanding_principal']}'),
                interestRate: Decimal.parse('${l['interest_rate']}'),
                interestPeriod: l['interest_period'] as String? ?? 'Per Annum',
                accruedInterest: Decimal.zero,
                interestCollected: Decimal.zero,
                startDate:
                    DateTime.tryParse(l['start_date'] ?? '') ?? DateTime.now(),
                dueDate:
                    DateTime.tryParse(l['due_date'] ?? '') ?? DateTime.now(),
                status: l['status'] == 'closed'
                    ? LoanStatus.closed
                    : (l['status'] == 'overdue'
                        ? LoanStatus.overdue
                        : LoanStatus.active),
              );
            }),
          );

        for (var i = 0; i < _borrowers.length; i++) {
          final b = _borrowers[i];
          final bLoans =
              _loans.where((l) => l.borrowerId == b.borrowerId).toList();
          final activeCount =
              bLoans.where((l) => l.status != LoanStatus.closed).length;
          final outstanding = bLoans.fold(
            Decimal.zero,
            (sum, l) => sum + l.outstandingPrincipal,
          );
          _borrowers[i] = Borrower(
            borrowerId: b.borrowerId,
            fullName: b.fullName,
            phoneNumber: b.phoneNumber,
            address: b.address,
            email: b.email,
            notes: b.notes,
            status: b.status,
            activeLoanCount: activeCount,
            outstandingBalance: outstanding,
            createdAt: b.createdAt,
          );
        }
      }

      if (dRes.statusCode == 200) {
        final dash = jsonDecode(dRes.body) as Map<String, dynamic>;
        _totalProfit = Decimal.tryParse('${dash['total_profit'] ?? 0}') ??
            Decimal.zero;
        final txList = (dash['recent_transactions'] as List<dynamic>?) ?? [];
        _transactions
          ..clear()
          ..addAll(
            txList.map((t) {
              final bId = t['borrower_id'] as String;
              final bName = _borrowers
                  .where((b) => b.borrowerId == bId)
                  .map((b) => b.fullName)
                  .firstOrNull ??
                  bId;
              return TransactionItem(
                transactionId: t['transaction_id'] as String,
                loanId: t['loan_id'] as String,
                borrowerId: bId,
                borrowerName: bName,
                type: t['transaction_type'] == 'disbursement'
                    ? TransactionType.disbursement
                    : TransactionType.repayment,
                amount: Decimal.parse('${t['amount']}'),
                principalComponent: Decimal.parse('${t['amount']}'),
                interestComponent: Decimal.zero,
                paymentMethod: t['payment_method'] as String? ?? 'Bank Transfer',
                transactionDate: DateTime.tryParse(t['transaction_date'] ?? '') ??
                    DateTime.now(),
              );
            }),
          );
      }

      notifyListeners();
    } catch (_) {
      // Keep current in-memory state if backend is unreachable.
    }
  }

  Future<void> addBorrower({
    required String fullName,
    required String phoneNumber,
    String? address,
    String? email,
    String? notes,
  }) async {
    final id = 'BRW-${100 + _borrowers.length + 1}';
    _borrowers.insert(
      0,
      Borrower(
        borrowerId: id,
        fullName: fullName,
        phoneNumber: phoneNumber,
        address: address,
        email: email,
        notes: notes,
        status: BorrowerStatus.active,
        activeLoanCount: 0,
        outstandingBalance: Decimal.zero,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();

    try {
      await http.post(
        Uri.parse('$baseUrl/borrowers'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'full_name': fullName,
          'phone_number': phoneNumber,
          'address': address,
          'email': email,
          'notes': notes,
        }),
      );
      await loadFromBackend();
    } catch (_) {}
  }

  Future<void> addLoan({
    required Borrower borrower,
    required Decimal principalAmount,
    Decimal? upfrontProfit,
    required Decimal interestRate,
    required String interestPeriod,
    required DateTime startDate,
    required DateTime dueDate,
  }) async {
    final loanId = 'LN-2025-${10 + _loans.length + 1}';
    _loans.insert(
      0,
      Loan(
        loanId: loanId,
        borrowerId: borrower.borrowerId,
        borrowerName: borrower.fullName,
        principalAmount: principalAmount,
        outstandingPrincipal: principalAmount,
        interestRate: interestRate,
        interestPeriod: interestPeriod,
        accruedInterest: Decimal.zero,
        interestCollected: Decimal.zero,
        startDate: startDate,
        dueDate: dueDate,
        status: LoanStatus.active,
      ),
    );
    _totalProfit += upfrontProfit ?? Decimal.zero;
    notifyListeners();

    try {
      await http.post(
        Uri.parse('$baseUrl/loans'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'borrower_id': borrower.borrowerId,
          'principal_amount': principalAmount.toDouble(),
          'upfront_profit': (upfrontProfit ?? Decimal.zero).toDouble(),
          'interest_rate': interestRate.toDouble(),
          'interest_period': interestPeriod,
          'start_date': startDate.toIso8601String(),
          'due_date': dueDate.toIso8601String(),
        }),
      );
      await loadFromBackend();
    } catch (_) {}
  }

  Future<void> recordPayment({
    required String loanId,
    required Decimal amount,
    required DateTime date,
    required String method,
    String? reference,
  }) async {
    final index = _loans.indexWhere((l) => l.loanId == loanId);
    if (index == -1) return;

    final loan = _loans[index];
    final newOutstanding = loan.outstandingPrincipal - amount;
    final clampedOutstanding =
        newOutstanding > Decimal.zero ? newOutstanding : Decimal.zero;

    _loans[index] = Loan(
      loanId: loan.loanId,
      borrowerId: loan.borrowerId,
      borrowerName: loan.borrowerName,
      principalAmount: loan.principalAmount,
      outstandingPrincipal: clampedOutstanding,
      interestRate: loan.interestRate,
      interestPeriod: loan.interestPeriod,
      accruedInterest: loan.accruedInterest,
      interestCollected: loan.interestCollected,
      startDate: loan.startDate,
      dueDate: loan.dueDate,
      status:
          clampedOutstanding == Decimal.zero ? LoanStatus.closed : loan.status,
    );

    _transactions.insert(
      0,
      TransactionItem(
        transactionId: 'TXN-${100 + _transactions.length + 1}',
        loanId: loan.loanId,
        borrowerId: loan.borrowerId,
        borrowerName: loan.borrowerName,
        type: TransactionType.repayment,
        amount: amount,
        principalComponent: amount,
        interestComponent: Decimal.zero,
        paymentMethod: method,
        transactionDate: date,
      ),
    );
    notifyListeners();

    try {
      await http.post(
        Uri.parse('$baseUrl/payments'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'loan_id': loanId,
          'amount': amount.toDouble(),
          'payment_method': method,
          'reference_no': reference,
          'transaction_date': date.toIso8601String(),
        }),
      );
      await loadFromBackend();
    } catch (_) {}
  }

  void closeLoan(String loanId) {
    final index = _loans.indexWhere((l) => l.loanId == loanId);
    if (index == -1) return;

    final loan = _loans[index];
    _loans[index] = Loan(
      loanId: loan.loanId,
      borrowerId: loan.borrowerId,
      borrowerName: loan.borrowerName,
      principalAmount: loan.principalAmount,
      outstandingPrincipal: Decimal.zero,
      interestRate: loan.interestRate,
      interestPeriod: loan.interestPeriod,
      accruedInterest: loan.accruedInterest,
      interestCollected: loan.interestCollected,
      startDate: loan.startDate,
      dueDate: loan.dueDate,
      status: LoanStatus.closed,
    );
    notifyListeners();
  }
}
