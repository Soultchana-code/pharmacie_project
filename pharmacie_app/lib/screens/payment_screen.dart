// lib/screens/payment_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/payment_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/input_field.dart';
import '../widgets/custom_button.dart';

class PaymentScreen extends StatefulWidget {
  final int orderId;
  final double amount;
  const PaymentScreen({super.key, required this.orderId, required this.amount});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _phoneCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pay = context.watch<PaymentProvider>();
    final auth = context.watch<AuthProvider>();
    final token = auth.token;

    var customButton = CustomButton(
                  label: "Actualiser le statut",
                  icon: Icons.refresh,
                  onPressed: (token == null) ? () {} : () => context.read<PaymentProvider>().pollStatus(token),
                );
    return Scaffold(
      appBar: AppBar(title: const Text('Paiement Orange Money')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              InputField(
                controller: _phoneCtrl,
                label: "Numéro Orange Money",
                hint: "Ex: 07 XX XX XX",
                keyboardType: TextInputType.phone,
                validator: (v) => (v == null || v.isEmpty) ? "Champ requis" : null,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Montant à payer:", style: Theme.of(context).textTheme.titleMedium),
                  Text("${widget.amount.toStringAsFixed(2)} FCFA", style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 24),
              CustomButton(
                label: "Valider le paiement",
                icon: Icons.payment,
                loading: _loading || pay.status == 'LOADING',
                onPressed: (token == null || _phoneCtrl.text.trim().isEmpty)
                  ? () {}
                  : () {
                    setState(() => _loading = true);
                    context.read<PaymentProvider>().initOrangeMoney(
                        token,
                        phoneNumber: _phoneCtrl.text.trim(),
                        amount: widget.amount,
                        orderId: widget.orderId,
                      ).then((_) => setState(() => _loading = false));
                    },
              ),
              const SizedBox(height: 16),
              if (pay.status == 'PENDING' || pay.status == 'LOADING')
                customButton,
              const SizedBox(height: 16),
              if (pay.status == 'SUCCESS') const Text("Paiement réussi ✅"),
              if (pay.status == 'FAILED') const Text("Paiement échoué ❌"),
              if (pay.error != null) Text(pay.error!, style: const TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ),
    );
  }
}