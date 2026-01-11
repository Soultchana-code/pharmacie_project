import 'package:flutter/material.dart';
import '../models/medicine.dart';

class MedicineCard extends StatelessWidget {
  final Medicine medicine;
  final VoidCallback? onAddToCart;

  const MedicineCard({
    super.key,
    required this.medicine,
    this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.medication_outlined, color: theme.colorScheme.primary),
                const Spacer(),
                Text("${medicine.price.toStringAsFixed(2)} €",
                    style: theme.textTheme.labelLarge),
              ],
            ),
            const SizedBox(height: 8),
            Text(medicine.name,
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
            Text(medicine.categoryName,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.secondary)),
            const SizedBox(height: 6),
            Row(
              children: [
                Text("Stock: ${medicine.stock}", style: theme.textTheme.labelSmall),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: medicine.stock > 0 ? onAddToCart : null,
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text("Panier"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}