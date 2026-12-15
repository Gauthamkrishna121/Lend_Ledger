import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/data/lend_ledger_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../shared/models/borrower.dart';

class NewLoanScreen extends StatefulWidget {
  const NewLoanScreen({super.key});

  @override
  State<NewLoanScreen> createState() => _NewLoanScreenState();
}

class _NewLoanScreenState extends State<NewLoanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _principalController = TextEditingController();
  final _profitController = TextEditingController(text: '0');

  Borrower? _selectedBorrower;
  DateTime _startDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 180));

  @override
  void dispose() {
    _principalController.dispose();
    _profitController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _dueDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _dueDate = picked;
        }
      });
    }
  }

  void _createLoan(List<Borrower> borrowers) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final borrower = _selectedBorrower ?? (borrowers.isNotEmpty ? borrowers.first : null);
    if (borrower == null) return;

    final principal = Decimal.parse(_principalController.text.trim());
    final profit =
        Decimal.tryParse(_profitController.text.trim()) ?? Decimal.zero;

    context.read<LendLedgerState>().addLoan(
          borrower: borrower,
          principalAmount: principal,
          upfrontProfit: profit,
          interestRate: Decimal.zero,
          interestPeriod: 'Flat',
          startDate: _startDate,
          dueDate: _dueDate,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Created ${CurrencyFormatter.format(principal)} loan for ${borrower.fullName}',
        ),
        backgroundColor: AppColors.successGreen,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final borrowers = context.watch<LendLedgerState>().borrowers;
    final dateFmt = DateFormat('dd MMM yyyy');
    final activeBorrower =
        _selectedBorrower ?? (borrowers.isNotEmpty ? borrowers.first : null);

    return Scaffold(
      appBar: AppBar(title: const Text('New Loan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<Borrower>(
                initialValue: activeBorrower,
                decoration: const InputDecoration(labelText: 'Borrower *'),
                items: borrowers
                    .map(
                      (b) => DropdownMenuItem(
                        value: b,
                        child: Text('${b.fullName} (${b.phoneNumber})'),
                      ),
                    )
                    .toList(),
                onChanged: (b) => setState(() => _selectedBorrower = b),
                validator: (v) => v == null ? 'Select a borrower' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _principalController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Loan Amount (Repayable) *',
                  prefixText: '₹ ',
                ),
                validator: (v) {
                  final parsed = Decimal.tryParse((v ?? '').trim());
                  if (parsed == null || parsed <= Decimal.zero) {
                    return 'Enter a valid principal amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _profitController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Upfront Profit / Deduction',
                  prefixText: '₹ ',
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Net Cash Given (Disbursed)'),
                      Text(
                        CurrencyFormatter.format(
                          ((Decimal.tryParse(_principalController.text.trim()) ??
                                      Decimal.zero) -
                                  (Decimal.tryParse(
                                          _profitController.text.trim()) ??
                                      Decimal.zero))
                              .clamp(Decimal.zero, Decimal.fromInt(999999999))
                              as Decimal,
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.successGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickDate(isStart: true),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Start Date',
                        ),
                        child: Text(dateFmt.format(_startDate)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickDate(isStart: false),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Due Date',
                        ),
                        child: Text(dateFmt.format(_dueDate)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: () => _createLoan(borrowers),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.successGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Create Loan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
