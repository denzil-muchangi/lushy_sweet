import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/payment_card.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/add_payment_method_sheets.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'PAYMENTS',
          style: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Payment Methods',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const PaymentCard(
              type: 'Visa',
              last4: '4242',
              expiry: '12/26',
              isDefault: true,
            ),
            const PaymentCard(
              type: 'Bitcoin',
              last4: '3J98...6Yp1',
              subtitle: 'Primary Crypto Wallet',
              icon: Icons.currency_bitcoin,
            ),
            const PaymentCard(
              type: 'M-Pesa',
              last4: '0712...345',
              subtitle: 'Mobile Money',
              icon: Icons.phone_android,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                side: const BorderSide(color: Color(0xFFE2B259)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                AddPaymentMethodSheets.showPicker(context);
              },
              icon: const Icon(Icons.add, color: Color(0xFFE2B259)),
              label: const Text('ADD NEW METHOD',
                  style: TextStyle(color: Color(0xFFE2B259), fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 40),
            const Text(
              'Recent Transactions',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            const TransactionTile(
              title: 'Gold Membership',
              date: '21 Jun 2026',
              amount: '\$49.99',
              method: 'Visa •••• 4242',
            ),
            const TransactionTile(
              title: 'Credits Top-up',
              date: '18 Jun 2026',
              amount: '0.0024 BTC',
              method: 'Bitcoin Wallet',
            ),
          ],
        ),
      ),
    );
  }
}
