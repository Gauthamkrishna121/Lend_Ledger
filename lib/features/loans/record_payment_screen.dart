import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/data/lend_ledger_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../shared/models/loan.dart';

class RecordPaymentScreen extends StatefulWidget {
  const RecordPaymentScreen({super.key, required this.loan});

  final Loan loan;

  @override
  State<RecordPaymentScreen> createState() => _RecordPaymentScreenState();
}

class _RecordPaymentScreenState extends State<RecordPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _referenceController = TextEditingController();
  DateTime _paymentDate = DateTime.now();
  String _paymentMethod = 'Bank Transfer';
  late Loan _selectedLoan;

  @override
  void initState() {
    super.initState();
    _selectedLoan = widget.loan;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  Decimal get _enteredAmount =>
      Decimal.tryParse(_amountController.text.trim()) ?? Decimal.zero;

  Decimal get _interestAllocation {
    final dueInterest =
        _selectedLoan.accruedInterest - _selectedLoan.interestCollected;
    if (dueInterest <= Decimal.zero) return Decimal.zero;
    return _enteredAmount < dueInterest ? _enteredAmount : dueInterest;
  }

  Decimal get _principalAllocation {
    final remaining = _enteredAmount - _interestAllocation;
    return remaining > Decimal.zero ? remaining : Decimal.zero;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _paymentDate = picked);
    }
  }

  void _confirmPayment() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<LendLedgerState>().recordPayment(
          loanId: _selectedLoan.loanId,
          amount: _enteredAmount,
          date: _paymentDate,
          method: _paymentMethod,
          reference: _referenceController.text.trim().isEmpty
              ? null
              : _referenceController.text.trim(),
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Recorded ${CurrencyFormatter.format(_enteredAmount)} for Loan #${_selectedLoan.loanId}',
        ),
        backgroundColor: AppColors.successGreen,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final loans = context.watch<LendLedgerState>().loans;
    final dropdownLoans = loans.any((l) => l.loanId == _selectedLoan.loanId)
        ? loans
        : [_selectedLoan, ...loans];

    return Scaffold(
      appBar: AppBar(title: const Text('Record Payment')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _selectedLoan.loanId,
                decoration: const InputDecoration(
                  labelText: 'Loan ID',
                  prefixIcon: Icon(Icons.description_outlined),
                ),
                items: dropdownLoans
                    .map(
                      (l) => DropdownMenuItem(
                        value: l.loanId,
                        child: Text('Loan #${l.loanId} • ${l.borrowerName}'),
                      ),
                    )
                    .toList(),
                onChanged: (id) {
                  if (id == null) return;
                  final found = dropdownLoans.firstWhere((l) => l.loanId == id);
                  setState(() => _selectedLoan = found);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Payment Amount *',
                  prefixText: '₹ ',
                ),
                validator: (v) {
                  final parsed = Decimal.tryParse((v ?? '').trim());
                  if (parsed == null || parsed <= Decimal.zero) {
                    return 'Enter a valid amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Payment Date',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  child: Text(DateFormat('dd MMM yyyy').format(_paymentDate)),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _paymentMethod,
                decoration: const InputDecoration(labelText: 'Payment Method'),
                items: const [
                  DropdownMenuItem(
                    value: 'Bank Transfer',
                    child: Text('Bank Transfer'),
                  ),
                  DropdownMenuItem(value: 'UPI', child: Text('UPI')),
                  DropdownMenuItem(value: 'Cash', child: Text('Cash')),
                  DropdownMenuItem(value: 'Cheque', child: Text('Cheque')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _paymentMethod = v);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _referenceController,
                decoration: const InputDecoration(
                  labelText: 'Reference No. (Optional)',
                ),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Allocation Preview',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _AllocationColumn(
                              label: 'Principal',
                              amount: CurrencyFormatter.format(
                                _principalAllocation,
                              ),
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 32,
                            color: AppColors.border,
                          ),
                          Expanded(
                            child: _AllocationColumn(
                              label: 'Interest',
                              amount: CurrencyFormatter.format(
                                _interestAllocation,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _confirmPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryNavy,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Confirm Payment'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AllocationColumn extends StatelessWidget {
  const _AllocationColumn({required this.label, required this.amount});

  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.secondaryText,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          amount,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}
