import 'dart:ffi';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../core/utils/data_repository.dart';
import '../../models/transaction_model.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/custom_button.dart';

class AddTransactionScreen extends StatefulWidget {
  final TransactionModel? transactionModel;
  const AddTransactionScreen({Key? key, this.transactionModel})
    : super(key: key);

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _title = TextEditingController();
  final _amount = TextEditingController();
  String _category = 'Salary';
  TransactionType _type = TransactionType.income;
  DateTime _date = DateTime.now();
  final _notes = TextEditingController();

  final List<String> _categories = [
    'Salary',
    'Shopping',
    'Food',
    'Travel',
    'Bills',
  ];
  @override
  void initState() {
    super.initState();
    if (widget.transactionModel != null) {
      final transaction = widget.transactionModel!;
      _title.text = transaction.title;
      _amount.text = transaction.amount.toString();
      _category = transaction.category;
      _type = transaction.type;
      _date = transaction.date;
      _notes.text = transaction.notes ?? '';
    }
  }

  void _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> update() async {
    print("data updated");
    await DataRepository.instance.editTransaction(
     widget.transactionModel!.id,
   _title.text.trim(),
      int.parse(_amount.text.trim()),
      _category,
    _type == TransactionType.income ? 'income' : 'expense',
       _notes.text.trim(),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Transaction Uppdated Successfully')),
    );
    _clearForm();
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    final amountStr = _amount.text.trim();
    if (title.isEmpty || amountStr.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title and amount are required')),
      );
      return;
    }

    final amount = double.tryParse(amountStr);
    if (amount == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter a valid amount')));
      return;
    }

    // final t = TransactionModel(
    //   id: DateTime.now().millisecondsSinceEpoch.toString(),
    //   title: title,
    //   amount: amount,
    //   category: _category,
    //   type: _type,
    //   date: _date,
    //   notes: _notes.text.trim(),
    // );

    await DataRepository.instance.addTransaction(
      title: title,
      amount: amount.toInt(),
      category: _category,
      type: _type == TransactionType.income ? 'income' : 'expense',
      note: _notes.text.trim(),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Transaction Added Successfully')),
    );
    _clearForm();
  }

  void _clearForm() {
    _title.clear();
    _amount.clear();
    _notes.clear();
    setState(() {
      _category = 'Salary';
      _type = TransactionType.income;
      _date = DateTime.now();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.transactionModel != null
              ? 'Edit Transaction'
              : 'Add Transaction',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomTextField(
              label: 'Title',
              controller: _title,
              prefixIcon: Icons.title,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              label: 'Amount',
              controller: _amount,
              keyboardType: TextInputType.number,
              prefixIcon: Icons.attach_money,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _category,
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v ?? _category),
              decoration: const InputDecoration(labelText: 'Category'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<TransactionType>(
              value: _type,
              items: TransactionType.values
                  .map(
                    (t) => DropdownMenuItem(
                      value: t,
                      child: Text(
                        t == TransactionType.income ? 'Income' : 'Expense',
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _type = v ?? _type),
              decoration: const InputDecoration(labelText: 'Type'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Date: ${_date.day}/${_date.month}/${_date.year}',
                  ),
                ),
                TextButton(onPressed: _pickDate, child: const Text('Choose')),
              ],
            ),
            const SizedBox(height: 12),
            CustomTextField(
              label: 'Notes',
              controller: _notes,
              prefixIcon: Icons.note,
            ),
            const SizedBox(height: 20),
            CustomButton(
              label: 'Save Transaction',
              onPressed: widget.transactionModel != null ? update : _save,
            ),
          ],
        ),
      ),
    );
  }
}
