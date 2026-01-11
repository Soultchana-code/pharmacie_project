import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orderId = ModalRoute.of(context)?.settings.arguments as String?;
    final ordersProvider = context.watch<OrdersProvider>();
    final order = ordersProvider.orders.firstWhere((e) => e.id == orderId, orElse: () => Order(
      id: 'N/A',
      pharmacyName: 'N/A',
      items: [],
      date: 'N/A',
      address: 'N/A',
      status: 'N/A',
    ));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Détails de la commande')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Statut', style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            Chip(label: Text(order.status), backgroundColor: theme.colorScheme.primaryContainer),
            const SizedBox(height: 16),
            Text('Informations', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            _InfoRow(label: 'Numéro', value: order.id),
            _InfoRow(label: 'Pharmacie', value: order.pharmacyName),
            _InfoRow(label: 'Date', value: order.date),
            _InfoRow(label: 'Adresse', value: order.address),
            const SizedBox(height: 16),
            Text('Articles', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            ...order.items.map((it) => _ItemRow(name: it.name, quantity: it.quantity, price: it.unitPrice)),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total', style: theme.textTheme.titleLarge),
                Text('${order.total.toStringAsFixed(2)} €', style: theme.textTheme.titleLarge),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final String name;
  final int quantity;
  final double price;
  const _ItemRow({required this.name, required this.quantity, required this.price});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text('Quantité: $quantity'),
          Text('${price.toStringAsFixed(2)} €'),
        ],
      ),
    );
  }
}

class OrdersProvider extends ChangeNotifier {
  final List<Order> _orders = [];

  List<Order> get orders => _orders;
}