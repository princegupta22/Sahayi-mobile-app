import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/app_errors.dart';
import '../../services/payment_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../l10n/strings.dart';
import '../../widgets/auth_header.dart';
import '../../widgets/primary_button.dart';
import '../auth/login_screen.dart';

/// Shows [child] (the app) only once the account has paid the one-time ₹149.
/// Otherwise shows the checkout. Used right after signup / login / app start.
class AccessGate extends StatefulWidget {
  final Widget child;
  const AccessGate({super.key, required this.child});

  @override
  State<AccessGate> createState() => _AccessGateState();
}

class _AccessGateState extends State<AccessGate> {
  bool _checking = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    setState(() {
      _checking = true;
      _failed = false;
    });
    try {
      await context.read<AuthProvider>().refreshPaid();
    } catch (_) {
      _failed = true;
    }
    if (mounted) setState(() => _checking = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_failed) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(S.of(context, 'err_network'), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                PrimaryButton(label: S.of(context, 'retry'), onPressed: _check),
              ],
            ),
          ),
        ),
      );
    }
    final paid = context.watch<AuthProvider>().hasPaid;
    return paid ? widget.child : const PaymentScreen();
  }
}

/// Checkout for the one-time ₹149 that unlocks the app. Cannot be skipped;
/// once the server confirms, [AccessGate] swaps it for the app.
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  static const _purpose = PaymentPurpose.access;
  bool _loading = false;

  Future<void> _pay() async {
    final auth = context.read<AuthProvider>();
    setState(() => _loading = true);
    try {
      final outcome = await PaymentService.pay(
        purpose: _purpose,
        userId: auth.userId!,
      );
      if (!mounted || outcome == PaymentOutcome.cancelled) return;
      if (outcome == PaymentOutcome.pending) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.read(context, 'payment_pending'))),
        );
        return;
      }
      // Trust the server, not the checkout callback.
      if (!await auth.refreshPaid()) throw StateError('payment_failed');
      if (!mounted) return;
      await _showSuccess(); // AccessGate then shows the app
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.read(context, errorKeyFor(e)))));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signOut() async {
    await context.read<AuthProvider>().signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _showSuccess() => showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      Future.delayed(const Duration(milliseconds: 1100), () {
        if (dialogContext.mounted && Navigator.of(dialogContext).canPop()) {
          Navigator.of(dialogContext).pop();
        }
      });
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: const BoxDecoration(
                  color: AppColors.leaf,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 36),
              ),
              const SizedBox(height: 18),
              Text(
                S.read(context, 'payment_success'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: AppTheme.headingSize,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    const perks = ['perk_listing', 'perk_contacts', 'perk_message'];

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthHeader(
              title: S.of(context, 'access_title'),
              subtitle: S.of(context, 'access_subtitle'),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.divider),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.leaf.withValues(alpha: 0.10),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        S.of(context, 'access_fee'),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _purpose.price,
                        style: const TextStyle(
                          fontSize: 56,
                          fontWeight: FontWeight.w800,
                          color: AppColors.forest,
                        ),
                      ),
                      Text(
                        S.of(context, 'incl_taxes'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.forest,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        S.of(context, 'one_time'),
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Divider(),
                      const SizedBox(height: 18),
                      for (final (i, key) in perks.indexed) ...[
                        if (i > 0) const SizedBox(height: 12),
                        _Perk(text: S.of(context, key)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!PaymentService.supported) ...[
                      Text(
                        S.of(context, 'err_android_only'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    PrimaryButton(
                      label: S.of(context, 'pay_now'),
                      loading: _loading,
                      // Purchases only exist on Android (Google Play).
                      onPressed: PaymentService.supported ? _pay : null,
                    ),
                    TextButton(
                      onPressed: _loading ? null : _signOut,
                      child: Text(S.of(context, 'logout')),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Perk extends StatelessWidget {
  final String text;
  const _Perk({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.check_circle_rounded, color: AppColors.leaf, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}
