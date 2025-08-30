import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/calculation.dart';
import '../state/calculator_provider.dart';

class SubscriptionPage extends StatelessWidget {
  const SubscriptionPage({super.key});

  void _mockPayment(BuildContext context, SubscriptionPlan plan) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text('Pay Rs.${plan.amount} for ${plan.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton.icon(
                  onPressed: () => _confirmPayment(context, plan, 'GPay'),
                  icon: const Icon(Icons.payment),
                  label: const Text('GPay')),
              ElevatedButton.icon(
                  onPressed: () => _confirmPayment(context, plan, 'PhonePe'),
                  icon: const Icon(Icons.payment),
                  label: const Text('PhonePe')),
              ElevatedButton.icon(
                  onPressed: () => _confirmPayment(context, plan, 'Paytm'),
                  icon: const Icon(Icons.payment),
                  label: const Text('Paytm')),
              ElevatedButton.icon(
                  onPressed: () => _confirmPayment(context, plan, 'UPI'),
                  icon: const Icon(Icons.payment),
                  label: const Text('UPI')),
              ElevatedButton.icon(
                  onPressed: () => _confirmPayment(context, plan, 'Netbanking'),
                  icon: const Icon(Icons.payment),
                  label: const Text('Netbanking')),
            ],
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        );
      },
    );
  }

  void _confirmPayment(BuildContext context, SubscriptionPlan plan, String method) {
    Provider.of<CalculatorProvider>(context, listen: false).subscribe(plan);
    Navigator.pop(context); // Close payment dialog
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Paid Rs.${plan.amount} via $method! Plan activated.')),
    );
    Navigator.pop(context); // Return to calculator
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange.shade50,
      appBar: AppBar(
        title: const Text('Subscribe to Access Calculator'),
        backgroundColor: Colors.orange,
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: plans.map((plan) {
          return Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 6,
            margin: const EdgeInsets.symmetric(vertical: 12),
            color: Colors.orange.shade100,
            child: ListTile(
              title: Text(
                plan.name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              subtitle: Text('Rs.${plan.amount}', style: const TextStyle(fontSize: 16)),
              trailing: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade400,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Pay'),
                onPressed: () => _mockPayment(context, plan),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
