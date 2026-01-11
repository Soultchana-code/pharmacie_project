import 'package:flutter/material.dart';
import 'package:pharmacie_app/services/api_service.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/pharmacy_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: SafeArea(
        child: user == null
            ? const Center(child: Text('Aucun utilisateur connecté.'))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 12),
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Icon(Icons.person_outline, size: 40, color: theme.colorScheme.onPrimaryContainer),
                    ),
                    const SizedBox(height: 12),
                    Text(user.name, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(user.email, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 12),
                    _InfoTile(label: 'Téléphone', value: user.phone, icon: Icons.phone_outlined),
                    const SizedBox(height: 10),
                    _InfoTile(label: 'Adresse', value: user.address, icon: Icons.location_on_outlined),
                    const SizedBox(height: 24),
                    if (!user.isPharmacy) _PrescriptionSubmit(email: user.email),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          context.read<AuthProvider>().logout();
                          Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                        },
                        icon: const Icon(Icons.logout),
                        label: const Text('Déconnexion'),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String? value;
  final IconData icon;
  const _InfoTile({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.secondary)),
                const SizedBox(height: 4),
                Text(value ?? '', style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PrescriptionSubmit extends StatefulWidget {
  final String? email;
  const _PrescriptionSubmit({required this.email});
  @override
  State<_PrescriptionSubmit> createState() => _PrescriptionSubmitState();
}

class _PrescriptionSubmitState extends State<_PrescriptionSubmit> {
  final _noteCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Soumettre une prescription (texte démo)', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(controller: _noteCtrl, decoration: const InputDecoration(labelText: 'Note/Prescription')),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: _loading
                  ? null
                  : () async {
                      setState(() => _loading = true);
                      await context.read<PharmacyProvider>().validatePrescription('dummy', true); // ensures provider refresh
                      await context.read<PharmacyProvider>().addCategory('', ''); // no-op refresh
                      // Real submit:
                      // ApiService.instance.submitPrescription(widget.email, _noteCtrl.text.trim());
                      await ApiService.instance.submitPrescription(widget.email ?? '', _noteCtrl.text.trim());
                      await context.read<PharmacyProvider>().refreshAll();
                      setState(() => _loading = false);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prescription soumise')));
                        _noteCtrl.clear();
                      }
                    },
              icon: const Icon(Icons.send_outlined),
              label: _loading ? const Text('Envoi...') : const Text('Envoyer'),
            ),
          ),
        ]),
      ),
    );
  }
}