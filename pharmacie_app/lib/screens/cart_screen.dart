import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/orders_provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Panier')),
      body: SafeArea(
        child: cart.items.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.shopping_cart_outlined, size: 64, color: theme.colorScheme.primary),
                    const SizedBox(height: 16),
                    Text('Votre panier est vide', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.pushNamed(context, '/home'),
                      icon: const Icon(Icons.storefront_outlined),
                      label: const Text('Commencer vos achats'),
                    ),
                  ],
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ...cart.items.map((it) => Card(
                        elevation: 0,
                        child: ListTile(
                          title: Text(it.medicine.name),
                          subtitle: Text('Qté: ${it.quantity} • ${it.medicine.price.toStringAsFixed(2)} €'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => context.read<CartProvider>().remove(it.medicine.id),
                          ),
                        ),
                      )),
                  const Divider(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total', style: theme.textTheme.titleLarge),
                      Text('${cart.total.toStringAsFixed(2)} €', style: theme.textTheme.titleLarge),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final auth = context.read<AuthProvider>();
                      final orderProvider = context.read<OrderProvider>();
                      final items = cart.items
                          .map((it) => OrderItem(
                                medicineId: it.medicine.id,
                                name: it.medicine.name,
                                quantity: it.quantity,
                                unitPrice: it.medicine.price,
                              ))
                          .toList();
                      final o = await orderProvider.placeOrder(
                        pharmacyName: auth.user?.isPharmacy == true ? auth.user!.name : 'Pharmacie Centrale',
                        items: items,
                        address: auth.user?.address ?? 'Adresse inconnue',
                      );
                      cart.clear();
                      if (context.mounted) {
                        Navigator.pushNamed(context, '/order-details', arguments: o.id);
                      }
                    },
                    icon: const Icon(Icons.lock_outline),
                    label: const Text('Payer (simulé)'),
                  ),
                ],
              ),
      ),
    );
  }
}


