import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class BudgetCalculatorPage extends StatefulWidget {
  const BudgetCalculatorPage({super.key});

  @override
  State<BudgetCalculatorPage> createState() => _BudgetCalculatorPageState();
}

class _BudgetCalculatorPageState extends State<BudgetCalculatorPage> {
  String destination = 'Jaflong';

  final travelers = TextEditingController(text: '2');
  final days = TextEditingController(text: '1');
  final limit = TextEditingController();

  final expenses = List.generate(6, (_) => TextEditingController());

  final titles = [
    'Transportation',
    'Accommodation',
    'Food & Drinks',
    'Entry Tickets',
    'Local Transport',
    'Other Expenses',
  ];

  double get total =>
      expenses.fold(0, (sum, c) => sum + (double.tryParse(c.text) ?? 0));

  int get people => int.tryParse(travelers.text) ?? 1;

  double get budget => double.tryParse(limit.text) ?? 0;

  Widget field(String title, TextEditingController c) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        keyboardType: TextInputType.number,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: title,
          prefixText: '৳ ',
          filled: true,
          fillColor: AppColors.sage,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  @override
  void dispose() {
    travelers.dispose();
    days.dispose();
    limit.dispose();
    for (var c in expenses) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Trip Budget Planner'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Plan Your Sylhet Trip!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 18),

          DropdownButtonFormField<String>(
            initialValue: destination,
            decoration: const InputDecoration(
              labelText: 'Destination',
              border: OutlineInputBorder(),
            ),
            items: [
              'Jaflong',
              'Ratargul',
              'Sreemangal',
              'Lalakhal',
              'Bichanakandi',
              'Madhabkunda',
              'Other',
            ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) => setState(() => destination = v!),
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(child: field('Travelers', travelers)),
              const SizedBox(width: 10),
              Expanded(child: field('Days', days)),
            ],
          ),

          const SizedBox(height: 12),
          const Text(
            'Trip Expenses',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          for (int i = 0; i < expenses.length; i++)
            field(titles[i], expenses[i]),

          field('Maximum Budget (Optional)', limit),

          const SizedBox(height: 15),

          Card(
            color: AppColors.sage,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text('Estimated Total Budget'),
                  const SizedBox(height: 8),
                  Text(
                    '৳ ${total.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const Divider(),
                  Text('Destination: $destination'),
                  Text('Duration: ${days.text} Days'),
                  Text('Travelers: ${travelers.text}'),
                  Text(
                    'Per Person: ৳ ${(total / (people > 0 ? people : 1)).toStringAsFixed(0)}',
                  ),
                  if (limit.text.isNotEmpty)
                    Text(
                      total > budget
                          ? 'Over Budget: ৳ ${(total - budget).toStringAsFixed(0)}'
                          : 'Remaining: ৳ ${(budget - total).toStringAsFixed(0)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: total > budget ? Colors.red : AppColors.primary,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
