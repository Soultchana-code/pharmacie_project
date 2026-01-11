import 'package:flutter/material.dart';
import 'package:pharmacie_app/models/order.dart';
import 'package:provider/provider.dart';
import '../providers/pharmacy_provider.dart';

class PharmacyDashboard extends StatefulWidget {
  const PharmacyDashboard({super.key});
  @override
  State<PharmacyDashboard> createState() => _PharmacyDashboardState();
}

class _PharmacyDashboardState extends State<PharmacyDashboard> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<PharmacyProvider>().refreshAll();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard Pharmacie')),
      body: SafeArea(
        child: Column(
          children: [
            TabBarHeader(current: _tab, onChanged: (i) => setState(() => _tab = i)),
            const Divider(height: 1),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: const [
                  CategoriesTab(),
                  MedicinesTab(),
                  OrdersTab(),
                  PrescriptionsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _tab == 0
          ? FloatingActionButton.extended(
              onPressed: () => _showAddCategoryDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Ajouter catégorie'),
            )
          : _tab == 1
              ? FloatingActionButton.extended(
                  onPressed: () => _showAddMedicineDialog(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Ajouter médicament'),
                )
              : null,
    );
  }

  void _showAddCategoryDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Nouvelle catégorie'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nom')),
          TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              await context.read<PharmacyProvider>().addCategory(nameCtrl.text.trim(), descCtrl.text.trim());
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  void _showAddMedicineDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final catCtrl = TextEditingController();
    final symCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final stockCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Nouveau médicament'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nom')),
            TextField(controller: catCtrl, decoration: const InputDecoration(labelText: 'Catégorie')),
            TextField(controller: symCtrl, decoration: const InputDecoration(labelText: 'Symptôme')),
            TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Prix'), keyboardType: TextInputType.number),
            TextField(controller: stockCtrl, decoration: const InputDecoration(labelText: 'Stock'), keyboardType: TextInputType.number),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              final price = double.tryParse(priceCtrl.text) ?? 0;
              final stock = int.tryParse(stockCtrl.text) ?? 0;
              await context.read<PharmacyProvider>().addMedicine(nameCtrl.text.trim(), catCtrl.text.trim(), symCtrl.text.trim(), price, stock);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }
}

class TabBarHeader extends StatelessWidget {
  final int current;
  final ValueChanged<int> onChanged;
  const TabBarHeader({super.key, required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final items = const ['Catégories', 'Médicaments', 'Commandes', 'Prescriptions'];
    return SizedBox(
      height: 56,
      child: Row(
        children: List.generate(items.length, (i) {
          final selected = i == current;
          return Expanded(
            child: InkWell(
              onTap: () => onChanged(i),
              child: Container(
                alignment: Alignment.center,
                color: selected ? Theme.of(context).colorScheme.primaryContainer : null,
                child: Text(items[i], style: TextStyle(fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class CategoriesTab extends StatelessWidget {
  const CategoriesTab({super.key});
  @override
  Widget build(BuildContext context) {
    final ph = context.watch<PharmacyProvider>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: ph.categories
          .map((c) => Card(
                elevation: 0,
                child: ListTile(
                  title: Text(c.name),
                  subtitle: Text(c.description),
                ),
              ))
          .toList(),
    );
  }
}

class MedicinesTab extends StatelessWidget {
  const MedicinesTab({super.key});
  @override
  Widget build(BuildContext context) {
    final ph = context.watch<PharmacyProvider>();
    Theme.of(context);
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: ph.medicines.length,
      itemBuilder: (context, i) {
        final m = ph.medicines[i];
        final stockCtrl = TextEditingController(text: m.stock.toString());
        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(m.name),
            subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${m.category} • ${m.symptom}'),
              Text('Prix: ${m.price.toStringAsFixed(2)} €'),
              Row(
                children: [
                  SizedBox(
                    width: 80,
                    child: TextField(
                      controller: stockCtrl,
                      decoration: const InputDecoration(labelText: 'Stock'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () async {
                      final s = int.tryParse(stockCtrl.text) ?? m.stock;
                      await context.read<PharmacyProvider>().updateStock(m.id, s);
                    },
                    child: const Text('Mettre à jour'),
                  ),
                ],
              ),
            ]),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => context.read<PharmacyProvider>().deleteMedicine(m.id),
            ),
          ),
        );
      },
    );
  }
}

class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key});
  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersProvider>().orders;
    final theme = Theme.of(context);
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, i) {
        final o = orders[i];
        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(o.id.toString(), style: theme.textTheme.titleMedium),
            subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${o.items.length} article(s) • ${o.total.toStringAsFixed(2)} €'),
              Text(o.createdAt),
              Text('Adresse: ${o.address}'),
            ]),
            trailing: PopupMenuButton<String>(
              onSelected: (s) => context.read<OrdersProvider>().updateStatus(o.id.toString(), s),
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'En attente', child: Text('En attente')),
                PopupMenuItem(value: 'En cours', child: Text('En cours')),
                PopupMenuItem(value: 'Livré', child: Text('Livré')),
              ],
              child: Chip(label: Text(o.status), backgroundColor: theme.colorScheme.primaryContainer),
            ),
          ),
        );
      },
    );
  }
}

class PrescriptionsTab extends StatelessWidget {
  const PrescriptionsTab({super.key});
  @override
  Widget build(BuildContext context) {
    final ph = context.watch<PharmacyProvider>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: ph.prescriptions
          .map((p) => Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text('Prescription ${p.id}'),
                  subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Utilisateur: ${p.userEmail}'),
                    Text('Note: ${p.note}'),
                  ]),
                    trailing: PopupMenuButton<String>(
                    onSelected: (s) => context.read<PharmacyProvider>().validatePrescription(p.id, s == 'Valider'),
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'Valider', child: Text('Valider')),
                      PopupMenuItem(value: 'Rejeter', child: Text('Rejeter')),
                    ],
                    child: Chip(label: Text(p.status), backgroundColor: Theme.of(context).colorScheme.primaryContainer),
                  ),
                ),
              ))
          .toList(),
    );
  }
}

class OrdersProvider extends ChangeNotifier {
  // Add this field to store orders
  final List<Order> _orders = [];

  // Getter for orders
  List<Order> get orders => _orders;

  // existing code

  Future<void> updateStatus(String orderId, String status) async {
    // Implementation to update order status
    notifyListeners();
  }
}