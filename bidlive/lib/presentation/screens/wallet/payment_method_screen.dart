import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/app_providers.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/loading_overlay.dart';

class PaymentMethodScreen extends ConsumerStatefulWidget {
  final double amount;
  
  const PaymentMethodScreen({super.key, required this.amount});

  @override
  ConsumerState<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends ConsumerState<PaymentMethodScreen> {
  bool _isLoading = false;
  String _selectedMethod = 'card';

  Future<void> _processPayment() async {
    setState(() => _isLoading = true);

    final result = await ref.read(userRepositoryProvider).topUpWallet(widget.amount);
    
    if (mounted) {
      setState(() => _isLoading = false);
      result.fold(
        (f) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(f.message), backgroundColor: AppTheme.error),
          );
        },
        (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('\$${widget.amount.toStringAsFixed(2)} added to your wallet! 💰'),
              backgroundColor: AppTheme.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
          // Navigate back to the wallet or home
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/wallet');
          }
        },
      );
    }
  }

  Widget _buildPaymentOption(String id, String title, String subtitle, IconData icon) {
    final isSelected = _selectedMethod == id;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primaryOrange : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 32, color: isSelected ? AppTheme.primaryOrange : Colors.grey),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: isSelected ? AppTheme.primaryOrange : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _isLoading,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Payment Method'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Select a Payment Method', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('You are adding \$${widget.amount.toStringAsFixed(2)} to your wallet.', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 24),
            _buildPaymentOption('card', 'Credit / Debit Card', 'Visa, MasterCard, Amex', Icons.credit_card),
            _buildPaymentOption('paypal', 'PayPal', 'Pay securely via PayPal', Icons.paypal),
            _buildPaymentOption('apple', 'Apple Pay', 'Quick and secure checkout', Icons.apple),
            const SizedBox(height: 32),
            PrimaryButton(
              onPressed: _processPayment,
              label: 'Pay \$${widget.amount.toStringAsFixed(2)} Now',
            ),
          ],
        ),
      ),
    );
  }
}
