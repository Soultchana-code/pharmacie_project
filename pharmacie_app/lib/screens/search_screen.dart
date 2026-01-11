import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/auth_provider.dart';
import '../models/medicine.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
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
    final catalog = context.watch<CatalogProvider>();
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Recherche de médicaments")),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: "Nom du médicament...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchCtrl.clear();
                    _selectedCategory = null;
                    _symptomFilter = null;
                    if (auth.token != null) {
                      context.read<CatalogProvider>().searchMedicines(auth.token!);
                    }
                  },
                ),
              ),
              onChanged: (q) {
                if (auth.token != null) {
                  context.read<CatalogProvider>().searchMedicines(
                    auth.token!,
                    q: q,
                    category: _selectedCategory,
                    symptom: _symptomFilter,
                  );
                }
              },
            ),
            const SizedBox(height: 12),
            DropdownButton<String>(
              value: _selectedCategory,
              hint: const Text("Catégorie"),
              items: [
                const DropdownMenuItem(value: null, child: Text("Toutes")),
                ...catalog.categories.map((c) => DropdownMenuItem(value: c.name, child: Text(c.name))),
              ],
              onChanged: (v) {
                setState(() => _selectedCategory = v);
                if (auth.token != null) {
                  context.read<CatalogProvider>().searchMedicines(
                    auth.token!,
                    q: _searchCtrl.text,
                    category: _selectedCategory,
                    symptom: _symptomFilter,
                  );
                }
              },
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(labelText: "Symptôme"),
              onChanged: (v) {
                _symptomFilter = v.trim();
                if (auth.token != null) {
                  context.read<CatalogProvider>().searchMedicines(
                    auth.token!,
                    q: _searchCtrl.text,
                    category: _selectedCategory,
                    symptom: _symptomFilter,
                  );
                }
              },
            ),
            const SizedBox(height: 16),
            Text("Résultats", style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            ...catalog.medicines.cast<Medicine>().map((m) => Card(
                  elevation: 0,
                  child: ListTile(
                    title: Text(m.name),
                    subtitle: Text("${m.categoryName} • ${m.price} €"),
                    trailing: Text("Stock: ${m.stock}"),
                  ),
                )),
          ]),
        ),
      ),
    );
  }
}