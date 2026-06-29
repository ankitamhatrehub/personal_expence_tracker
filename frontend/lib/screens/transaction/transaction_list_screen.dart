import 'package:flutter/material.dart';
import '../../core/utils/data_repository.dart';
import '../../widgets/transaction_tile.dart';

class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({Key? key}) : super(key: key);

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    DataRepository.instance.getTransactions().whenComplete(() {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = DataRepository.instance.transactions;

    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : items.isEmpty
            ? const Center(child: Text('No transactions yet'))
            : ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) =>
                    TransactionTile(transaction: items[index]),
              ),
      ),
    );
  }
}
