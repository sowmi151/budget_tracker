import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Budget Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const BudgetHomePage(),
    );
  }
}

class Expense {
  final String category;
  final String note;
  final double amount;
  final DateTime date;

  Expense({
    required this.category,
    required this.note,
    required this.amount,
    required this.date,
  });
}

class BudgetHomePage extends StatefulWidget {
  const BudgetHomePage({super.key});

  @override
  State<BudgetHomePage> createState() => _BudgetHomePageState();
}

class _BudgetHomePageState extends State<BudgetHomePage> {
  final List<Expense> _expenses = [];
  double _budget = 0;

  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _budgetController = TextEditingController();
  String _selectedCategory = 'Food';

  final List<String> _categories = [
    'Food',
    'Transport',
    'Bills',
    'Shopping',
    'Fun',
    'Other',
  ];

  final Map<String, Color> _categoryColors = {
    'Food': Colors.deepOrange,
    'Transport': const Color.fromARGB(255, 76, 194, 80),
    'Bills': Colors.indigo,
    'Shopping': const Color.fromARGB(255, 0, 120, 150),
    'Fun': Colors.purple,
    'Other': Colors.grey,
  };

  double get _totalSpent =>
      _expenses.fold(0, (sum, e) => sum + e.amount);

  String _formatRupees(double amount) {
    return '₹${amount.toStringAsFixed(2)}';
  }

  void _addExpense() {
    final amountText = _amountController.text.trim();
    final amount = double.tryParse(amountText);

    if (amount == null || amount <= 0) return;

    setState(() {
      _expenses.insert(
        0,
        Expense(
          category: _selectedCategory,
          note: _noteController.text.trim(),
          amount: amount,
          date: DateTime.now(),
        ),
      );
      _amountController.clear();
      _noteController.clear();
    });
  }

  void _deleteExpense(int index) {
    setState(() {
      _expenses.removeAt(index);
    });
  }

  void _updateBudget(String value) {
    setState(() {
      _budget = double.tryParse(value) ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isOverBudget = _budget > 0 && _totalSpent > _budget;
    final progress = _budget > 0
        ? (_totalSpent / _budget).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Budget Tracker'),
      ),
      body: Column(
        children: [
          // Summary card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Column(
              children: [
                const Text('Total Spent', style: TextStyle(fontSize: 14)),
                const SizedBox(height: 4),
                Text(
                  _formatRupees(_totalSpent),
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: isOverBudget ? Colors.red : Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Monthly Budget: ₹'),
                    SizedBox(
                      width: 100,
                      child: TextField(
                        controller: _budgetController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          isDense: true,
                          hintText: '0',
                        ),
                        onChanged: _updateBudget,
                      ),
                    ),
                  ],
                ),
                if (_budget > 0) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: Colors.grey.shade300,
                      color: isOverBudget ? Colors.red : Colors.green,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isOverBudget
                        ? 'Over budget by ${_formatRupees(_totalSpent - _budget)}'
                        : '${_formatRupees(_budget - _totalSpent)} left',
                    style: TextStyle(
                      fontSize: 12,
                      color: isOverBudget ? Colors.red : Colors.grey.shade700,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Add expense form
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Amount (₹)',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: _categories
                            .map((c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(c),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setState(() => _selectedCategory = value!);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _noteController,
                  decoration: const InputDecoration(
                    labelText: 'Note (optional)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _addExpense,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Add Expense'),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Expense list
          Expanded(
            child: _expenses.isEmpty
                ? const Center(
                    child: Text(
                      'No expenses yet.\nAdd your first one above.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    itemCount: _expenses.length,
                    itemBuilder: (context, index) {
                      final e = _expenses[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              _categoryColors[e.category] ?? Colors.grey,
                          child: Text(
                            e.category[0],
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(e.note.isEmpty ? e.category : e.note),
                        subtitle: Text(
                          '${e.category} · ${e.date.day}/${e.date.month}/${e.date.year}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _formatRupees(e.amount),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20),
                              onPressed: () => _deleteExpense(index),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}