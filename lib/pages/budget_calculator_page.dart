import 'package:flutter/material.dart';

class BudgetCalculatorPage extends StatefulWidget {
  const BudgetCalculatorPage({super.key});

  @override
  State<BudgetCalculatorPage> createState() => _BudgetCalculatorPageState();
}

class _BudgetCalculatorPageState extends State<BudgetCalculatorPage> {
  final transport = TextEditingController();
  final hotel = TextEditingController();
  final food = TextEditingController();
  final others = TextEditingController();

  double get total =>
      (double.tryParse(transport.text) ?? 0) +
      (double.tryParse(hotel.text) ?? 0) +
      (double.tryParse(food.text) ?? 0) +
      (double.tryParse(others.text) ?? 0);

  Widget budgetField(String title, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: title,
          prefixText: '৳ ',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  @override
  void dispose() {
    transport.dispose();
    hotel.dispose();
    food.dispose();
    others.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trip Budget Calculator')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            budgetField('Transport Cost', transport),
            budgetField('Hotel Cost', hotel),
            budgetField('Food Cost', food),
            budgetField('Other Expenses', others),
            const SizedBox(height: 25),
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  children: [
                    const Text(
                      'Estimated Total Budget',
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '৳ ${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
