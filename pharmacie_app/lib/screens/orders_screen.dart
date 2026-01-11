import 'package:flutter/material.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Exemple de liste de commandes (vide pour tester le message)
    final orders = <Map<String, dynamic>>[
      {
        'orderId': 'ORD-1764602961829',
        'pharmacy': 'Pharmacie Centrale',
        'itemCount': 2,
        'total': 25.60,
        'date': '01 Dec 2025, 15:29',
        'status': 'Livré',
      },
      // 👉 Mets la liste vide [] pour tester le message "Aucune commande"
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Commandes'),
        backgroundColor: theme.colorScheme.primary,
      ),
      body: SafeArea(
        child: orders.isEmpty
            ? const Center(
                child: Text(
                  'Aucune commande pour le moment',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Center(
                    child: Text('Historique des commandes'),
                  ),
                  const SizedBox(height: 16),
                  for (var o in orders)
                    _OrderCard(
                      orderId: o['orderId'],
                      pharmacy: o['pharmacy'],
                      itemCount: o['itemCount'],
                      total: o['total'],
                      date: o['date'],
                      status: o['status'],
                      onTap: () => Navigator.pushNamed(context, '/order-details'),
                    ),
                ],
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, '/new-order');
        },
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Nouvelle commande'),
        backgroundColor: theme.colorScheme.primary,
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final String orderId;
  final String pharmacy;
  final int itemCount;
  final double total;
  final String date;
  final String status;
  final VoidCallback onTap;

  const _OrderCard({
    required this.orderId,
    required this.pharmacy,
    required this.itemCount,
    required this.total,
    required this.date,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        title: Text(orderId, style: theme.textTheme.titleMedium),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(pharmacy),
            Text('$itemCount article(s) • ${total.toStringAsFixed(2)} €'),
            Text(date),
          ],
        ),
        trailing: Chip(
          label: Text(status),
          backgroundColor: theme.colorScheme.primaryContainer,
        ),
      ),
    );
  }
}