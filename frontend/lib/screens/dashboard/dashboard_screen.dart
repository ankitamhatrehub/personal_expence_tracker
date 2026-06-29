import 'package:flutter/material.dart';
import '../../widgets/dashboard_card.dart';
import '../../core/utils/data_repository.dart';
import '../../core/constants/colors.dart';
import '../../models/transaction_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final repo = DataRepository.instance;
  double totalIncome = 0;
  double totalExpense = 0;
  double balance = 0;
  bool isLoading = false;
  @override
  void initState() async {
    // TODO: implement initState
    super.initState();
    setState(() {
      isLoading = true;
    });
    await repo.getTransactions();
    calcualtions();
  }

  void calcualtions() {
    totalIncome = repo.transactions
        .where((t) => t.type == TransactionType.income)
        .fold<double>(0, (p, e) => p + e.amount);
    totalExpense = repo.transactions
        .where((t) => t.type == TransactionType.expense)
        .fold<double>(0, (p, e) => p + e.amount);
    balance = totalIncome - totalExpense;
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Good Morning, Ankita 👋',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Here is your financial overview',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.subtitle,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Balance Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.secondary],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total Balance',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: Colors.white70),
                                ),
                                Icon(
                                  Icons.visibility_off,
                                  color: Colors.white70,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '₹${balance.toStringAsFixed(0)}',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Income',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(color: Colors.white70),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '₹${totalIncome.toStringAsFixed(0)}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Expense',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(color: Colors.white70),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '₹${totalExpense.toStringAsFixed(0)}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Builder(
                        builder: (context) {
                          final columns = constraints.maxWidth > 600 ? 4 : 2;
                          // Reserve horizontal padding (left+right) and gaps between cards
                          final horizontalPadding =
                              32; // 16 left + 16 right from parent padding
                          final totalGapWidth = (columns - 1) * 12;
                          final cardWidth =
                              (constraints.maxWidth -
                                  horizontalPadding -
                                  totalGapWidth) /
                              columns;
                          // Desired card height (responsive); increase for larger widths
                          final desiredCardHeight = constraints.maxWidth > 600
                              ? 110.0
                              : 100.0;
                          final childAspectRatio =
                              cardWidth / desiredCardHeight;

                          return GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: columns,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: childAspectRatio,
                            children: [
                              DashboardCard(
                                icon: Icons.arrow_downward,
                                title: 'Total Income',
                                amount: '₹${totalIncome.toStringAsFixed(0)}',
                                color: AppColors.success,
                              ),
                              DashboardCard(
                                icon: Icons.arrow_upward,
                                title: 'Total Expense',
                                amount: '₹${totalExpense.toStringAsFixed(0)}',
                                color: AppColors.danger,
                              ),
                              DashboardCard(
                                icon: Icons.account_balance_wallet,
                                title: 'Remaining Balance',
                                amount: '₹${balance.toStringAsFixed(0)}',
                                color: AppColors.primary,
                              ),
                              DashboardCard(
                                icon: Icons.calendar_today,
                                title: 'This Month Expense',
                                amount: '₹8,000',
                                color: Colors.orange,
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
