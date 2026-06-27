import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:payorc_flutter_v2/data/models/billing_details.dart';
import 'package:payorc_flutter_v2/data/models/customer_details.dart';
import 'package:payorc_flutter_v2/data/models/order_details.dart';
import 'package:payorc_flutter_v2/data/models/payment_request.dart';
import 'package:payorc_flutter_v2/data/models/payment_response.dart';
import 'package:payorc_flutter_v2/data/models/shipping_details.dart';
import 'package:payorc_flutter_v2/data/models/urls.dart';
import 'package:payorc_flutter_v2/payorc_sdk_impl.dart';
import 'package:payorc_flutter_v2/ui/payment_options/embedded_payorc_payment_widgets.dart';

// ── Shared payment request ────────────────────────────────────────────────────
final PaymentRequest sharedPaymentRequest = PaymentRequest.submitOrder(
  paymentToken: '',
  orderDetails: [
    OrderDetails(
      mOrderId: 'order-${DateTime.now().millisecondsSinceEpoch}',
      amount: '1.00',
      currency: 'AED',
      description: 'PayOrc Embedded Demo',
      convenienceFee: '0',
      quantity: '1',
    ),
  ],
  customerDetails: const CustomerDetails(
    mCustomerId: '1',
    name: 'Asif Ali',
    email: 'asifali@gmail.com',
    mobile: '500000000',
    code: '+971',
  ),
  billingDetails: const BillingDetails(
    addressLine1: 'Dubai Marina',
    addressLine2: '',
    city: 'Dubai',
    country: 'AE',
    province: 'Dubai',
    pin: '500086',
  ),
  shippingDetails: const ShippingDetails(
    shippingName: 'Asif Ali',
    shippingEmail: 'asifali@gmail.com',
    shippingCode: '971',
    shippingMobile: '500000000',
    addressLine1: 'Dubai Marina',
    addressLine2: '',
    city: 'Dubai',
    province: 'Dubai',
    country: 'AE',
    pin: '500086',
    locationPin: '',
    shippingCurrency: 'AED',
    shippingAmount: '0',
  ),
  urls: const Urls(success: '', cancel: '', failure: ''),
);

// ── App colours ───────────────────────────────────────────────────────────────
const _kBg = Color(0xFF0D0F14);
const _kSurface = Color(0xFF171A22);
const _kCard = Color(0xFF1E2130);
const _kBorder = Color(0xFF2A2D3E);
const _kAccent = Color(0xFF4F8EFF);
const _kAccentLight = Color(0xFF7AAAFF);
const _kGreen = Color(0xFF22C55E);
const _kOrange = Color(0xFFF97316);
const _kRed = Color(0xFFEF4444);
const _kTextPrimary = Color(0xFFEBEDF2);
const _kTextSecondary = Color(0xFF8B90A7);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  PayorcSdk.init(
    merchantKey: 'test-PZX3WQW29QK',
    merchantSecret: 'sec-XF3F7M29K0',
    environment: PayorcEnvironment.sandbox,
    // tabbyApiKey: 'pk_test_...', // ← your Tabby key
    // tabbyMerchantCode: 'ae',
  );

  runApp(const PayOrcDemoApp());
}

class PayOrcDemoApp extends StatelessWidget {
  const PayOrcDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PayOrc Embedded Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _kBg,
        colorScheme: const ColorScheme.dark(
          primary: _kAccent,
          surface: _kSurface,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      navigatorObservers: [...PayorcSdk.botToastNavigatorObservers],
      builder: PayorcSdk.wrapMaterialAppBuilder(),
      home: const MainShell(),
    );
  }
}

// ── Bottom-nav shell ──────────────────────────────────────────────────────────
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  static const _tabs = [
    _TabItem(icon: Icons.payments_outlined, activeIcon: Icons.payments, label: 'Tabby'),
    _TabItem(icon: Icons.credit_card_outlined, activeIcon: Icons.credit_card, label: 'Card'),
    _TabItem(icon: Icons.apple_outlined, activeIcon: Icons.apple, label: 'Apple Pay'),
    _TabItem(icon: Icons.g_mobiledata_outlined, activeIcon: Icons.g_mobiledata, label: 'Google Pay'),
  ];

  late final List<Widget> _screens = [
    TabbyPayScreen(paymentRequest: sharedPaymentRequest),
    CardPayScreen(paymentRequest: sharedPaymentRequest),
    ApplePayScreen(paymentRequest: sharedPaymentRequest),
    GooglePayScreen(paymentRequest: sharedPaymentRequest),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildNavBar(),
    );
  }

  Widget _buildNavBar() {
    return Container(
      decoration: const BoxDecoration(
        color: _kSurface,
        border: Border(top: BorderSide(color: _kBorder, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(_tabs.length, (i) {
              final tab = _tabs[i];
              final selected = _currentIndex == i;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _currentIndex = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            selected ? tab.activeIcon : tab.icon,
                            key: ValueKey(selected),
                            color: selected ? _kAccent : _kTextSecondary,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tab.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                            color: selected ? _kAccent : _kTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _TabItem {
  const _TabItem({required this.icon, required this.activeIcon, required this.label});
  final IconData icon;
  final IconData activeIcon;
  final String label;
}

// ── Shared helpers ────────────────────────────────────────────────────────────

/// Standard order summary card used across all screens.
class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.amount, required this.currency, required this.description});
  final String amount;
  final String currency;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _kAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.receipt_long_outlined, color: _kAccent, size: 20),
              ),
              const SizedBox(width: 12),
              const Text(
                'Order Summary',
                style: TextStyle(
                  color: _kTextPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: _kBorder, height: 1),
          const SizedBox(height: 16),
          _orderRow('Description', description),
          const SizedBox(height: 10),
          _orderRow('Customer', 'Asif Ali'),
          const SizedBox(height: 10),
          _orderRow('Email', 'asifali@gmail.com'),
          const SizedBox(height: 16),
          const Divider(color: _kBorder, height: 1),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total', style: TextStyle(color: _kTextSecondary, fontSize: 14)),
              Text(
                '$currency $amount',
                style: const TextStyle(
                  color: _kTextPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _orderRow(String key, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(key, style: const TextStyle(color: _kTextSecondary, fontSize: 13)),
        Text(value, style: const TextStyle(color: _kTextPrimary, fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

/// Payment method badge shown below the order card.
class _MethodBadge extends StatelessWidget {
  const _MethodBadge({required this.icon, required this.label, required this.color, required this.subtitle});
  final IconData icon;
  final String label;
  final Color color;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: _kTextSecondary, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Standard page header / app bar area.
class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, top + 20, 24, 24),
      decoration: const BoxDecoration(
        color: _kSurface,
        border: Border(bottom: BorderSide(color: _kBorder)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: _kTextPrimary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: _kTextSecondary, fontSize: 13)),
        ],
      ),
    );
  }
}

/// Snackbar helper for success / error / info states.
void showPaymentSnackBar(
  BuildContext context, {
  required String message,
  required bool success,
  IconData? icon,
}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(
            icon ?? (success ? Icons.check_circle_outline : Icons.error_outline),
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: const TextStyle(fontSize: 13))),
        ],
      ),
      backgroundColor: success ? _kGreen : _kRed,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      duration: const Duration(seconds: 4),
    ),
  );
}

void showTabbyStatusSnackBar(BuildContext context, Object? error) {
  final msg = error?.toString() ?? '';
  if (msg.toLowerCase().contains('rejected')) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.cancel_outlined, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Expanded(child: Text('Payment not approved. Tabby was unable to approve your purchase.')),
          ],
        ),
        backgroundColor: _kOrange,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 4),
      ),
    );
  } else if (msg.isNotEmpty) {
    showPaymentSnackBar(context, message: 'Tabby: $msg', success: false);
  }
  // silent for empty (user tapped back / close)
}

// ══════════════════════════════════════════════════════════════════════════════
// SCREEN 1 — TABBY
// ══════════════════════════════════════════════════════════════════════════════
class TabbyPayScreen extends StatelessWidget {
  const TabbyPayScreen({super.key, required this.paymentRequest});
  final PaymentRequest paymentRequest;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: Column(
        children: [
          const _PageHeader(
            title: 'Tabby — Buy Now Pay Later',
            subtitle: 'Split your purchase into easy instalments',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _OrderCard(
                    amount: paymentRequest.orderDetails.first.amount,
                    currency: paymentRequest.orderDetails.first.currency,
                    description: paymentRequest.orderDetails.first.description,
                  ),
                  const SizedBox(height: 20),
                  const _MethodBadge(
                    icon: Icons.payments_outlined,
                    label: 'Tabby BNPL',
                    color: _kAccent,
                    subtitle: 'Pay in 4 interest-free instalments',
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'TAP TO PAY WITH TABBY',
                    style: TextStyle(
                      color: _kTextSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  PayorcEmbeddedTabbyButton(
                    paymentRequest: paymentRequest,
                    tabbyCheckoutLauncherContext: context,
                    onTabbyAuthorized: () {
                      showPaymentSnackBar(
                        context,
                        message: 'Tabby payment authorized! ✓',
                        success: true,
                      );
                    },
                    onTabbyError: (error) {
                      showTabbyStatusSnackBar(context, error);
                    },
                  ),
                  const SizedBox(height: 24),
                  _InfoNote(
                    icon: Icons.info_outline_rounded,
                    text: 'Tabby button appears only when your API key and checkout customization are configured.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// SCREEN 2 — CARD
// ══════════════════════════════════════════════════════════════════════════════
class CardPayScreen extends StatelessWidget {
  const CardPayScreen({super.key, required this.paymentRequest});
  final PaymentRequest paymentRequest;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: Column(
        children: [
          const _PageHeader(
            title: 'Pay with Card',
            subtitle: 'Visa, Mastercard, Amex, JCB accepted',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _OrderCard(
                    amount: paymentRequest.orderDetails.first.amount,
                    currency: paymentRequest.orderDetails.first.currency,
                    description: paymentRequest.orderDetails.first.description,
                  ),
                  const SizedBox(height: 20),
                  const _MethodBadge(
                    icon: Icons.credit_card_outlined,
                    label: 'Card Payment',
                    color: Color(0xFF818CF8),
                    subtitle: 'Secure 3D-authenticated card payment',
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'TAP TO ENTER CARD DETAILS',
                    style: TextStyle(
                      color: _kTextSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Embedded "Pay with Card" button from SDK
                  payorcEmbeddedOpenPayWithCard(
                    context: context,
                    checkoutRequest: paymentRequest,
                    onSuccessPayment: (submittingCtx) {
                      Navigator.of(submittingCtx).pop();
                      showPaymentSnackBar(
                        context,
                        message: 'Card payment successful! ✓',
                        success: true,
                      );
                    },
                    onPaymentFailed: (submitModalCtx, message, {code}) {
                      debugPrint('Card payment failed: $message ($code)');
                      showPaymentSnackBar(
                        context,
                        message: 'Payment failed: $message',
                        success: false,
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  _cardBrandRow(),
                  const SizedBox(height: 16),
                  _InfoNote(
                    icon: Icons.lock_outline_rounded,
                    text: 'Your card details are encrypted and processed securely through PayOrc.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardBrandRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final label in ['VISA', 'MC', 'AMEX', 'JCB'])
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _kCard,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _kBorder),
            ),
            child: Text(
              label,
              style: const TextStyle(
                color: _kTextSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// SCREEN 3 — APPLE PAY
// ══════════════════════════════════════════════════════════════════════════════
class ApplePayScreen extends StatefulWidget {
  const ApplePayScreen({super.key, required this.paymentRequest});
  final PaymentRequest paymentRequest;

  @override
  State<ApplePayScreen> createState() => _ApplePayScreenState();
}

class _ApplePayScreenState extends State<ApplePayScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final (currency, amount) = PayorcSdk.customizationQueryForPaymentRequest(
      widget.paymentRequest,
    );
    await PayorcSdk.refreshCheckoutCustomization(
      currency: currency,
      amount: amount,
    );
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: Column(
        children: [
          const _PageHeader(
            title: 'Apple Pay',
            subtitle: 'Fast, secure one-tap payment with Touch/Face ID',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _OrderCard(
                    amount: widget.paymentRequest.orderDetails.first.amount,
                    currency: widget.paymentRequest.orderDetails.first.currency,
                    description: widget.paymentRequest.orderDetails.first.description,
                  ),
                  const SizedBox(height: 20),
                  const _MethodBadge(
                    icon: Icons.apple,
                    label: 'Apple Pay',
                    color: Color(0xFFE5E7EB),
                    subtitle: 'Authenticated with Touch ID or Face ID',
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'APPLE PAY BUTTON',
                    style: TextStyle(
                      color: _kTextSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (_loading)
                    const _LoadingButtonPlaceholder()
                  else
                    PayorcEmbeddedApplePayButton(
                      paymentRequest: widget.paymentRequest,
                      height: 54,
                      onPaymentSuccess: (PaymentResponse response, Map<String, dynamic> rawResult) {
                        showPaymentSnackBar(
                          context,
                          message: 'Apple Pay payment successful! ✓',
                          success: true,
                          icon: Icons.apple,
                        );
                      },
                      onPaymentError: (error) {
                        showPaymentSnackBar(
                          context,
                          message: 'Apple Pay error: $error',
                          success: false,
                        );
                      },
                    ),

                  if (!Platform.isIOS) ...[
                    const SizedBox(height: 16),
                    _PlatformUnavailableCard(
                      icon: Icons.apple,
                      title: 'iOS only',
                      message: 'Apple Pay is only available on iOS devices with Apple Pay configured.',
                    ),
                  ],

                  const SizedBox(height: 24),
                  const _InfoNote(
                    icon: Icons.shield_outlined,
                    text: 'Apple Pay tokens are passed directly to PayOrc without exposing your card number.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// SCREEN 4 — GOOGLE PAY
// ══════════════════════════════════════════════════════════════════════════════
class GooglePayScreen extends StatefulWidget {
  const GooglePayScreen({super.key, required this.paymentRequest});
  final PaymentRequest paymentRequest;

  @override
  State<GooglePayScreen> createState() => _GooglePayScreenState();
}

class _GooglePayScreenState extends State<GooglePayScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final (currency, amount) = PayorcSdk.customizationQueryForPaymentRequest(
      widget.paymentRequest,
    );
    await PayorcSdk.refreshCheckoutCustomization(
      currency: currency,
      amount: amount,
    );
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: Column(
        children: [
          const _PageHeader(
            title: 'Google Pay',
            subtitle: 'Quick checkout using your Google account',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _OrderCard(
                    amount: widget.paymentRequest.orderDetails.first.amount,
                    currency: widget.paymentRequest.orderDetails.first.currency,
                    description: widget.paymentRequest.orderDetails.first.description,
                  ),
                  const SizedBox(height: 20),
                  const _MethodBadge(
                    icon: Icons.g_mobiledata,
                    label: 'Google Pay',
                    color: Color(0xFF4285F4),
                    subtitle: 'Powered by your Google account & saved cards',
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'GOOGLE PAY BUTTON',
                    style: TextStyle(
                      color: _kTextSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (_loading)
                    const _LoadingButtonPlaceholder()
                  else
                    PayorcEmbeddedGooglePayButton(
                      paymentRequest: widget.paymentRequest,
                      height: 54,
                      onGooglePayResult: (Map<String, dynamic> result) {
                        showPaymentSnackBar(
                          context,
                          message: 'Google Pay result received ✓',
                          success: true,
                          icon: Icons.g_mobiledata,
                        );
                        debugPrint('Google Pay result: $result');
                      },
                      onPaymentError: (error) {
                        showPaymentSnackBar(
                          context,
                          message: 'Google Pay error: $error',
                          success: false,
                        );
                      },
                    ),

                  if (!Platform.isAndroid) ...[
                    const SizedBox(height: 16),
                    _PlatformUnavailableCard(
                      icon: Icons.android,
                      title: 'Android only',
                      message: 'Google Pay is only available on Android devices with Google Pay configured.',
                    ),
                  ],

                  const SizedBox(height: 24),
                  const _InfoNote(
                    icon: Icons.shield_outlined,
                    text: 'Google Pay tokens are passed directly to PayOrc without exposing card details.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared UI components ──────────────────────────────────────────────────────

class _InfoNote extends StatelessWidget {
  const _InfoNote({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _kAccent.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kAccent.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _kAccentLight, size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: _kTextSecondary, fontSize: 12, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown while checkout customization is loading (before the SDK button can render).
class _LoadingButtonPlaceholder extends StatelessWidget {
  const _LoadingButtonPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kBorder),
      ),
      child: const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: _kAccent,
          ),
        ),
      ),
    );
  }
}

class _PlatformUnavailableCard extends StatelessWidget {
  const _PlatformUnavailableCard({
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _kBorder),
      ),
      child: Column(
        children: [
          Icon(icon, color: _kTextSecondary, size: 40),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(color: _kTextPrimary, fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _kTextSecondary, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }
}
