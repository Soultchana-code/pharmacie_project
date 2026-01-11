// lib/screens/pharmacy_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pharmacy_provider.dart';
import '../providers/auth_provider.dart';

class PharmacyListScreen extends StatefulWidget {
  const PharmacyListScreen({super.key});
  @override
  State<PharmacyListScreen> createState() => _PharmacyListScreenState();
}

class _PharmacyListScreenState extends State<PharmacyListScreen> {
  @override
  void initState() {
    super.initState();
    final token = context.read<AuthProvider>().token;
    if (token != null) {
      Future.microtask(() => context.read<PharmacyProvider>().load(token));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PharmacyProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text("Choisir une pharmacie")),
      body: ListView.builder(
        itemCount: provider.pharmacies.length,
        itemBuilder: (context, i) {
          final ph = provider.pharmacies[i];
          final selected = provider.selected?['id'] == ph['id'];
          return ListTile(
            title: Text(ph['username'] ?? ph['name'] ?? 'Pharmacie'),
            subtitle: Text(ph['address'] ?? ''),
            trailing: selected ? const Icon(Icons.check_circle, color: Colors.green) : null,
            onTap: () => provider.select(ph),
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: provider.selected == null ? null : () => Navigator.pop(context, provider.selected),
          child: const Text("Valider"),
        ),
      ),
    );
  }
}