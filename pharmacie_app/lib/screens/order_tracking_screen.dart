import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/order_provider.dart';
import '../providers/auth_provider.dart';
import '../models/order.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    if (auth.token != null) {
      Future.microtask(() => context.read<OrderProvider>().loadOrders(auth.token!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>().orders;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Suivi des commandes")),
      body: SafeArea(
        child: orders.isEmpty
            ? const Center(child: Text("Aucune commande pour le moment"))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: orders.length,
                itemBuilder: (context, i) {
                  final Order o = orders[i];
                  return Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text("Commande ${o.id}"),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Pharmacie: ${o.pharmacyName}"),
                          Text("Adresse: ${o.address}"),
                          Text("Date: ${o.createdAt}"),
                          Text("Total: ${o.total.toStringAsFixed(2)} €"),
                        ],
                      ),
                      trailing: Chip(
                        label: Text(o.status),
                        backgroundColor: theme.colorScheme.primaryContainer,
                      ),
                      onTap: () {
                        Navigator.pushNamed(context, '/order-details', arguments: o.id);
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}


