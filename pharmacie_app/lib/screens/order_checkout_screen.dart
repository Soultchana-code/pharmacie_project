// lib/screens/order_checkout_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import './payment_screen.dart';

class OrderCheckoutScreen extends StatelessWidget {
  final int orderId;
  final double total;
  const OrderCheckoutScreen({super.key, required this.orderId, required this.total});

  @override
  Widget build(BuildContext context) {
    context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text("Confirmation de commande")),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text("Commande #$orderId", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text("Total: ${total.toStringAsFixed(2)} FCFA"),
            const Spacer(),
            ElevatedButton.icon(
              icon: const Icon(Icons.account_balance_wallet_outlined),
              label: const Text("Payer avec Orange Money"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PaymentScreen(orderId: orderId, amount: total),
                  ),
                );
              },
            ),
          ]),
        ),
      ),
    );
  }
}