import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/cart_provider.dart';
import '../services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();
  String? _selectedCategory;
  String? _symptomFilter;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final catalog = context.watch<CatalogProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pharmacie'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: "Recherche",
            onPressed: () => Navigator.pushNamed(context, '/search'),
          ),
          IconButton(
            icon: const Icon(Icons.receipt_long_outlined),
            tooltip: "Suivi commandes",
            onPressed: () => Navigator.pushNamed(context, '/order-tracking'),
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => Navigator.pushNamed(context, '/cart'),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.pushNamed(context, '/profile'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (user != null) ...[
              Text('Bonjour, ${user.name}', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
            ],
            TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Rechercher un médicament...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchCtrl.clear();
                    _selectedCategory = null;
                    _symptomFilter = null;
                    context.read<CatalogProvider>().search();
                  },
                ),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest,
                border: const OutlineInputBorder(borderSide: BorderSide.none),
              ),
              onChanged: (q) => context.read<CatalogProvider>().search(
                  q: q, category: _selectedCategory, symptom: _symptomFilter),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                DropdownButton<String>(
                  value: _selectedCategory,
                  hint: const Text('Catégorie'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Toutes')),
                    ...catalog.categories
                        .map((c) => DropdownMenuItem(value: c.name, child: Text(c.name))),
                  ],
                  onChanged: (v) {
                    setState(() => _selectedCategory = v);
                    context.read<CatalogProvider>().search(
                        q: _searchCtrl.text,
                        category: _selectedCategory,
                        symptom: _symptomFilter);
                  },
                ),
                SizedBox(
                  width: 220,
                  child: TextField(
                    decoration: const InputDecoration(
                        labelText: 'Symptôme', prefixIcon: Icon(Icons.sick_outlined)),
                    onChanged: (v) {
                      _symptomFilter = v.trim();
                      context.read<CatalogProvider>().search(
                          q: _searchCtrl.text,
                          category: _selectedCategory,
                          symptom: _symptomFilter);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Médicaments',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _MedicineGrid(medicines: catalog.searchResults.cast<Medicine>()),
          ]),
        ),
      ),
      floatingActionButton: user?.isPharmacy == true
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.pushNamed(context, '/pharmacy-dashboard'),
              icon: const Icon(Icons.dashboard_outlined),
              label: const Text('Pharmacie'),
            )
          : null,
    );
  }
}

class _MedicineGrid extends StatelessWidget {
  final List<Medicine> medicines;
  const _MedicineGrid({required this.medicines});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(builder: (context, constraints) {
      final cross = constraints.maxWidth > 900
          ? 4
          : constraints.maxWidth > 600
              ? 3
              : 2;
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: medicines.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cross,
          childAspectRatio: 3 / 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemBuilder: (context, i) {
          final m = medicines[i];
          return Card(
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(
                  children: [
                    Icon(Icons.medication_outlined, color: theme.colorScheme.primary),
                    const Spacer(),
                    Text('${m.price.toStringAsFixed(2)} €',
                        style: theme.textTheme.labelLarge),
                  ],
                ),
                const Spacer(),
                Text(m.name,
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                Text(m.category,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.secondary)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text('Stock: ${m.stock}', style: theme.textTheme.labelSmall),
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: m.stock > 0
                          ? () => context.read<CartProvider>().add(m)
                          : null,
                      icon: const Icon(Icons.add_shopping_cart),
                      label: const Text('Panier'),
                    ),
                  ],
                ),
              ]),
            ),
          );
        },
      );
    });
  }
}