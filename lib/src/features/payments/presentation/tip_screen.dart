import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fair_share/src/features/auth/presentation/theme_settings_controller.dart';
import 'package:fair_share/src/features/payments/data/stripe_payments_api.dart';

/// Minimal Stripe tips flow screen.
///
/// Allows a user to enter a tip amount and submit it via the Stripe SDK
/// boundary [StripePaymentsApi]. This is a placeholder UI that satisfies US2+
/// constitution requirements for the Stripe integration contract.
class TipScreen extends ConsumerStatefulWidget {
  const TipScreen({super.key});

  @override
  ConsumerState<TipScreen> createState() => _TipScreenState();
}

class _TipScreenState extends ConsumerState<TipScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  bool _loading = false;
  String? _error;
  bool _success = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final major = double.parse(_amountController.text.trim());
    final amountMinor = (major * 100).round();

    setState(() {
      _loading = true;
      _error = null;
      _success = false;
    });

    try {
      // In a real implementation this would:
      // 1. Call StripePaymentsApi.createTipIntent to get a clientSecret.
      // 2. Present the Stripe payment sheet.
      // 3. Confirm on success.
      //
      // For the MVP placeholder we just simulate the boundary call.
      final api = ref.read(stripePaymentsApiProvider);
      await api.createTipIntent(amountMinor, 'USD');
      if (!mounted) return;
      setState(() => _success = true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leave a Tip'),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            icon: const Icon(Icons.brightness_6),
            onPressed: () => ref
                .read(themeSettingsControllerProvider.notifier)
                .toggle(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Support the developers with a small tip 🙏',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Tip amount (USD)',
                  hintText: '1.00',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Enter an amount';
                  final n = double.tryParse(v.trim());
                  if (n == null || n <= 0) {
                    return 'Enter a valid positive amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _error!,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.error),
                  ),
                ),
              if (_success)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Thank you for your support! 🎉',
                    style: TextStyle(color: Colors.green),
                  ),
                ),
              FilledButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Send Tip'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
