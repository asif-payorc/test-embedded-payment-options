import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:payorc_flutter_v2/customization/payorc_sdk_embedded_customization.dart';
import 'package:payorc_flutter_v2/data/constants/payorc_gateway_urls.dart';
import 'package:payorc_flutter_v2/data/models/billing_details.dart';
import 'package:payorc_flutter_v2/data/models/card_data.dart';
import 'package:payorc_flutter_v2/data/models/customer_details.dart';
import 'package:payorc_flutter_v2/data/models/order_details.dart';
import 'package:payorc_flutter_v2/data/models/payment_request.dart';
import 'package:payorc_flutter_v2/data/models/shipping_details.dart';
import 'package:payorc_flutter_v2/data/models/urls.dart';
import 'package:payorc_flutter_v2/payorc.dart';
import 'package:payorc_flutter_v2/payorc_sdk_impl.dart';
import 'package:payorc_flutter_v2/ui/payment_options/embedded_payorc_payment_widgets.dart';

// ── Shared payment request ────────────────────────────────────────────────────
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

const _liveMerchantKey = 'live-PGO59CB19GJ';
const _liveMerchantSecret = 'sec-DY52LI19SR';
const _testMerchantKey = 'test-PMV0GSA30B7';
const _testMerchantSecret = 'sec-390BLZ3057';
const _defaultWebhookUrl = 'https://webhook.site/d12dc216-fbca-474a-a6c0-294a6741f745';

class AppSettings extends ChangeNotifier {
  AppSettings() {
    webhookUrlController.text = _defaultWebhookUrl;
  }

  bool useSandbox = false;
  bool useDevUrl = false;
  final TextEditingController webhookUrlController = TextEditingController();

  String get webhookUrl => webhookUrlController.text.trim().isEmpty
      ? _defaultWebhookUrl
      : webhookUrlController.text.trim();

  String get merchantKey => useSandbox ? _testMerchantKey : _liveMerchantKey;
  String get merchantSecret => useSandbox ? _testMerchantSecret : _liveMerchantSecret;
  PayorcEnvironment get environment => useSandbox ? PayorcEnvironment.sandbox : PayorcEnvironment.production;
  String get apiBaseUrl => useDevUrl ? 'https://dev-gateway.payorc.com/service-sdk/api/v1' : 'https://gateway.payorc.com/service-sdk/api/v1';

  Map<String, dynamic>? lastAddCardResponse;
  CardData? lastAddedCard;

  void setAddCardResponse(CardData card, {Map<String, dynamic>? rawResponse}) {
    lastAddedCard = card;
    lastAddCardResponse = rawResponse ?? {
      "status": "SUCCESS",
      "code": "200",
      "message": "Card tokenized successfully via /sdk/add-card",
      "timestamp": DateTime.now().toIso8601String(),
      "data": {
        "m_payment_token": card.paymentToken,
        "masked_card": card.maskedNumber,
        "cardholder_name": card.cardholderName,
        "expiry_month": card.expiryMonth,
        "expiry_year": card.expiryYear,
      }
    };
    notifyListeners();
  }

  void updateEnvironment(bool sandbox) {
    useSandbox = sandbox;
    initializeSdk();
    notifyListeners();
  }

  void updateApiUrl(bool dev) {
    useDevUrl = dev;
    initializeSdk();
    notifyListeners();
  }

  void updateWebhook(String value) {
    notifyListeners();
  }

  void initializeSdk() {
    PayorcGatewayUrls.customBaseUrl = apiBaseUrl;
    PayorcSdk.init(
      merchantKey: merchantKey,
      merchantSecret: merchantSecret,
      environment: environment,
    );
  }

  PaymentRequest getPaymentRequest() => PaymentRequest.submitOrder(
    action: 'AUTH_REVERSAL',
    paymentToken: '',
    orderDetails: [
      OrderDetails(
        mOrderId: '',
        amount: '1.00',
        currency: 'AED',
        description: '',
        convenienceFee: '',
        quantity: '',
      ),
    ],
    customerDetails: const CustomerDetails(
      mCustomerId: '1',
      name: 'Pawan Kushwaha',
      email: 'pawan@payorc.com',
      mobile: '500000000',
      code: '971',
    ),
    billingDetails: const BillingDetails(
      addressLine1: 'Dubai Marina',
      addressLine2: '',
      city: '',
      country: 'AE',
      province: '',
      pin: '',
    ),
    shippingDetails: const ShippingDetails(
      shippingName: 'Asif Ali',
      shippingEmail: 'asifali@gmail.com',
      shippingCode: '971',
      shippingMobile: '500000000',
      addressLine1: 'Dubai Marina',
      addressLine2: '',
      city: '',
      country: 'AE',
      province: '',
      pin: '',
      shippingCurrency: '',
      shippingAmount: '',
    ),
    urls: Urls(webhookUrl: webhookUrl),
    parameters: [
      {"alpha": ""},
      {"beta": ""},
      {"gamma": ""},
      {"delta": ""},
      {"epsilon": ""},
    ],
    customData: [
      {"alpha": ""},
      {"beta": ""},
      {"gamma": ""},
      {"delta": ""},
      {"epsilon": ""},
    ],
  );

  PaymentRequest getAddCardRequest() => PaymentRequest.addCard(
    customerDetails: const CustomerDetails(
      mCustomerId: '1',
      name: 'Asif Ali',
      email: 'asif.ali@payorc.com',
      mobile: '',
      code: '',
    ),
    billingDetails: const BillingDetails(
      addressLine1: 'Dubai Marina',
      addressLine2: '',
      city: 'Dubai',
      country: 'AE',
      province: '',
      pin: '',
    ),
    shippingDetails: const ShippingDetails(
      shippingName: '',
      shippingEmail: '',
      shippingCode: '',
      shippingMobile: '',
      addressLine1: '',
      addressLine2: '',
      city: 'Dubai',
      province: '',
      country: '',
      pin: '',
      locationPin: '',
      shippingCurrency: '',
      shippingAmount: '',
    ),
    urls: Urls(webhookUrl: webhookUrl),
    orderDetails: [
      OrderDetails.forAddCard(
        currency: "AED",
        amount: "1",
      ),
    ],
  );
}

final appSettings = AppSettings();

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
  appSettings.initializeSdk();

  runApp(const PayOrcDemoApp());
}

class PayOrcDemoApp extends StatelessWidget {
  const PayOrcDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PayOrc Embedded Demo',
      scaffoldMessengerKey: scaffoldMessengerKey,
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
    _TabItem(icon: Icons.add_card_outlined, activeIcon: Icons.add_card, label: 'Add Card'),
    _TabItem(icon: Icons.save_outlined, activeIcon: Icons.save, label: 'Google Pay'),
    _TabItem(icon: Icons.settings_outlined, activeIcon: Icons.settings, label: 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appSettings,
      builder: (context, _) {
        final currentPaymentRequest = appSettings.getPaymentRequest();
        final currentAddCardRequest = appSettings.getAddCardRequest();

        final screens = [
          TabbyPayScreen(paymentRequest: currentPaymentRequest),
          CardPayScreen(paymentRequest: currentPaymentRequest),
          SaveCardScreen(paymentRequest: currentAddCardRequest),
          GooglePayScreen(paymentRequest: currentPaymentRequest),
          const SettingsScreen(),
        ];

        return Scaffold(
          backgroundColor: _kBg,
          body: IndexedStack(
            index: _currentIndex,
            children: screens,
          ),
          bottomNavigationBar: _buildNavBar(),
        );
      },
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
void showPaymentSnackBar({
  required String message,
  required bool success,
  IconData? icon,
}) {
  scaffoldMessengerKey.currentState?.hideCurrentSnackBar();
  scaffoldMessengerKey.currentState?.showSnackBar(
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
    showPaymentSnackBar( message: 'Tabby: $msg', success: false);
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
                    onTabbyAuthorized: (launchCtx, merchantResponse) {
                      log('Tabby payment authorized: $merchantResponse');
                      showPaymentSnackBar(
                        message: 'Tabby payment authorized! ✓',
                        success: true,
                      );
                    },
                    onTabbyError: (error) {
                      log('Tabby payment error: $error');
                      showTabbyStatusSnackBar(context, error);
                    },
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {
                      PayOrc.tabby(
                        context: context,
                        paymentRequest: paymentRequest,
                        onTabbyAuthorized: (launchCtx, merchantResponse) {
                          log('Tabby direct authorized: $merchantResponse');
                        },
                        onTabbyError: (error) {
                          log('Tabby direct error: $error');
                        },
                      );
                    },
                    child: const Text('Tabby OnClick'),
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
                    style: PayorcEmbeddedCustomization.payWithCard(
                      backgroundColor: Colors.transparent,
                      // borderColor: Colors.white,
                    ),
                    context: context,
                    checkoutRequest: paymentRequest,
                    onSuccessPayment: (submittingCtx, merchantResponse) {
                      log('merchantResponse------>: $merchantResponse');
                    },
                    onPaymentFailed: (submitModalCtx, message, {code}) {
                      log("this is the payment request: ${paymentRequest.toString()}");                      debugPrint('Card payment failed: $message ($code)');
                    },
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {
                      PayOrc.addNewCard(
                        context,
                        paymentRequest: PaymentRequest.deriveForAddCard(paymentRequest),
                        onAddCard: (sheetCtx, card) {
                          final addCardPaymentRequest = PaymentRequest.deriveForAddCard(paymentRequest);
                          PayOrc.submitOrder(
                            context,
                            card: card,
                            paymentRequest: paymentRequest,
                            addCardPaymentRequest: addCardPaymentRequest,
                            onNewCardAdded: (_) {

                            },
                            onSuccessPayment: (submittingCtx, merchantResponse) {
                              showPaymentSnackBar(
                                message: 'Card payment successful ✓',
                                success: true,
                              );
                            },
                            onPaymentFailed: (submitModalCtx, message, {code}) {
                              showPaymentSnackBar(
                                message: 'Card payment failed: $message',
                                success: false,
                              );
                            },
                          );
                        },
                      );
                    },
                    child: const Text('Submit Order with Card', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 16),
                  
                  // New Direct Payment Flow Test
                  const Divider(color: _kBorder),
                  const SizedBox(height: 16),
                  const Text(
                    'DIRECT SDK PAYMENT (CUSTOM ACTION)',
                    style: TextStyle(
                      color: _kTextSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kAccent.withValues(alpha: 0.2),
                      foregroundColor: _kAccentLight,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: _kAccent),
                      ),
                    ),
                    onPressed: () {
                      // Simulating a payment with an existing token and custom action
                      final customRequest = PaymentRequest.submitOrder(
                        action: 'SALE', // Custom action test
                        paymentToken: 'endPTm9NZ2dwQUJIR295TThja3d4UT09', // Mock token from user's example
                        orderDetails: paymentRequest.orderDetails,
                        customerDetails: paymentRequest.customerDetails,
                        billingDetails: paymentRequest.billingDetails,
                        shippingDetails: paymentRequest.shippingDetails,
                        urls: paymentRequest.urls,
                      );
                      
                      PayOrc.submitOrder(
                        context,
                        // Dummy card data for token payment (only token is used if present)
                        card: const CardData(
                          cardholderName: 'Asif Ali',
                          expiryMonth: '08',
                          expiryYear: '29',
                          cvv: '123',
                          paymentToken: 'endPTm9NZ2dwQUJIR295TThja3d4UT09',
                        ),
                        paymentRequest: customRequest,
                        addCardPaymentRequest: PaymentRequest.deriveForAddCard(customRequest),
                        onNewCardAdded: (_) {},
                        onSuccessPayment: (ctx, response) {
                          showPaymentSnackBar(
                            message: 'Direct Payment Success: ${response['status']}',
                            success: true,
                          );
                        },
                        onPaymentFailed: (ctx, msg, {code}) {
                          showPaymentSnackBar(
                            message: 'Direct Payment Failed: $msg',
                            success: false,
                          );
                        },
                      );
                    },
                    child: const Text('Test SALE Action with Token'),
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
// SCREEN 2.5 — ADD CARD ONLY
// ══════════════════════════════════════════════════════════════════════════════
class SaveCardScreen extends StatelessWidget {
  const SaveCardScreen({super.key, required this.paymentRequest});
  final PaymentRequest paymentRequest;

  @override
  Widget build(BuildContext context) {
    final response = appSettings.lastAddCardResponse;
    final card = appSettings.lastAddedCard;
    final jsonString = response != null ? const JsonEncoder.withIndent('  ').convert(response) : '';

    return Scaffold(
      backgroundColor: _kBg,
      body: Column(
        children: [
          const _PageHeader(
            title: 'Add / Save Card',
            subtitle: 'Securely tokenize and save your card for future use',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _kCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _kBorder),
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.security_outlined, color: _kAccent, size: 48),
                        SizedBox(height: 16),
                        Text(
                          'Tokenization Mode',
                          style: TextStyle(color: _kTextPrimary, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'This scenario uses PaymentRequest.addCard() which triggers the /sdk/add-card API directly.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: _kTextSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'TAP TO ADD A NEW CARD',
                    style: TextStyle(
                      color: _kTextSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Using direct PayOrc.addNewCard call to avoid SDK modifications
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      PayOrc.addNewCard(
                        context,
                        paymentRequest: paymentRequest,
                        onAddCard: (sheetCtx, card) {
                          debugPrint('Card added successfully: ${card.maskedNumber}, Token: ${card.paymentToken}');
                          appSettings.setAddCardResponse(card, rawResponse: card.rawResponse);

                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            showPaymentSnackBar(
                              message: '${card.maskedNumber} is added, with token number: ${card.paymentToken} ✓',
                              success: true,
                            );

                            showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (ctx) => AddCardResponseSheet(
                                response: appSettings.lastAddCardResponse!,
                                card: card,
                              ),
                            );
                          });
                        },
                      );
                    },
                    child: const Text('Add New Card', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 24),
                  const _InfoNote(
                    icon: Icons.info_outline_rounded,
                    text: 'In this mode, no payment is processed. The card is only verified and tokenized.',
                  ),

                  if (response != null) ...[
                    const SizedBox(height: 28),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'LAST ADD-CARD API RESPONSE',
                          style: TextStyle(
                            color: _kTextSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (ctx) => AddCardResponseSheet(
                                response: response,
                                card: card,
                              ),
                            );
                          },
                          icon: const Icon(Icons.open_in_full, size: 14),
                          label: const Text('Expand', style: TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(16),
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
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: _kGreen,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                '200 OK / SUCCESS',
                                style: TextStyle(color: _kGreen, fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                              const Spacer(),
                              IconButton(
                                tooltip: 'Copy Response JSON',
                                icon: const Icon(Icons.copy, color: _kAccent, size: 18),
                                onPressed: () {
                                  Clipboard.setData(ClipboardData(text: jsonString));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Response copied!'), duration: Duration(seconds: 2)),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            constraints: const BoxConstraints(maxHeight: 220),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _kSurface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: _kBorder),
                            ),
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: SelectableText(
                                jsonString,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                  color: Color(0xFF7DD3FC),
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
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
// SCREEN 3 — PAYMENT OPTIONS SHEET
// ══════════════════════════════════════════════════════════════════════════════
class OptionsSheetScreen extends StatelessWidget {
  const OptionsSheetScreen({super.key, required this.paymentRequest});
  final PaymentRequest paymentRequest;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: Column(
        children: [
          const _PageHeader(
            title: 'Payment Options',
            subtitle: 'Choose from multiple payment methods',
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
                  const SizedBox(height: 28),
                  const Text(
                    'TAP TO OPEN PAYMENT SHEET',
                    style: TextStyle(
                      color: _kTextSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      PayorcSdk.instance.showOptionsSheet(
                        context,
                        paymentRequest: paymentRequest,
                        onAddNewCard: (card) {
                          PayOrc.submitOrder(context,
                              card: card,
                              paymentRequest: paymentRequest,
                              addCardPaymentRequest: paymentRequest,
                              onSuccessPayment: (context, Map<String, dynamic> result){
                               showPaymentSnackBar(message: result["message"], success: true);
                              },
                              // onPaymentFailed: (context, ),
                              onNewCardAdded: (card){});
                        },

                        onConfirm: () {
                          showPaymentSnackBar(
                            message: 'Payment confirmed! ✓',
                            success: true,
                          );
                        },
                      );
                    },
                    child: const Text('Open Payment Sheet',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 24),
                  const _InfoNote(
                    icon: Icons.info_outline_rounded,
                    text: 'This opens the standard PayOrc bottom sheet containing all enabled methods like Apple Pay, Google Pay, and Card.',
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
                          message: 'Google Pay result received ✓',
                          success: true,
                          icon: Icons.g_mobiledata,
                        );
                        debugPrint('Google Pay result: $result');
                      },
                      onPaymentError: (error) {
                        showPaymentSnackBar(
                          message: 'Alert: $error',
                          success: false,
                        );
                      },
                    ),

                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4285F4),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () {
                      PayOrc.googlePay(
                        paymentRequest: widget.paymentRequest,
                        onGooglePayResult: (Map<String, dynamic> result) {
                          debugPrint('Google Pay result: $result');
                        },
                        onGooglePayError: (error) {
                          showPaymentSnackBar(
                            message: 'Google Pay failed: $error',
                            success: false,
                          );
                        },
                      );
                    },
                    child: const Text('Trigger Google Pay'),
                  ),

                  if (Platform.isIOS) ...[
                    const SizedBox(height: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () {
                        PayOrc.applePay(
                          paymentRequest: widget.paymentRequest,
                          onApplePayResult: (Map<String, dynamic> result) {
                            showPaymentSnackBar(
                              message: 'Apple Pay result received ✓',
                              success: true,
                              icon: Icons.apple,
                            );
                            debugPrint('Apple Pay result: $result');
                          },
                          onApplePayError: (error) {
                            showPaymentSnackBar(
                              message: 'Apple Pay failed: $error',
                              success: false,
                            );
                          },
                        );
                      },
                      child: const Text('Trigger Apple Pay'),
                    ),
                  ],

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

// ══════════════════════════════════════════════════════════════════════════════
// SCREEN 5 — SETTINGS & CONFIGURATION
// ══════════════════════════════════════════════════════════════════════════════
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: Column(
        children: [
          const _PageHeader(
            title: 'Settings & Config',
            subtitle: 'Manage API keys, environment URLs & webhooks',
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: appSettings,
              builder: (context, _) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ── Key Mode Toggle ──────────────────────────────
                      _buildSettingCard(
                        title: 'Key Mode (Sandbox / Live)',
                        subtitle: 'Toggle between Test Keys and Live Keys',
                        icon: Icons.key_outlined,
                        iconColor: appSettings.useSandbox ? _kGreen : _kAccent,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  appSettings.useSandbox ? 'Sandbox (Test Keys)' : 'Production (Live Keys)',
                                  style: TextStyle(
                                    color: appSettings.useSandbox ? _kGreen : _kAccent,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  appSettings.useSandbox ? 'Key: test-PMV0GSA30B7' : 'Key: live-PGO59CB19GJ',
                                  style: const TextStyle(color: _kTextSecondary, fontSize: 12),
                                ),
                              ],
                            ),
                            Switch.adaptive(
                              value: appSettings.useSandbox,
                              onChanged: (val) => appSettings.updateEnvironment(val),
                              activeColor: _kGreen,
                              inactiveThumbColor: _kAccent,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── URL Toggle ───────────────────────────────────
                      _buildSettingCard(
                        title: 'Gateway Endpoint (Dev / Prod)',
                        subtitle: 'Toggle target API URL host',
                        icon: Icons.alt_route_outlined,
                        iconColor: appSettings.useDevUrl ? _kOrange : _kAccent,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    appSettings.useDevUrl ? 'Dev Gateway' : 'Production Gateway',
                                    style: TextStyle(
                                      color: appSettings.useDevUrl ? _kOrange : _kAccent,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    appSettings.apiBaseUrl,
                                    style: const TextStyle(color: _kTextSecondary, fontSize: 11),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Switch.adaptive(
                              value: appSettings.useDevUrl,
                              onChanged: (val) => appSettings.updateApiUrl(val),
                              activeColor: _kOrange,
                              inactiveThumbColor: _kAccent,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── Webhook URL Input ────────────────────────────
                      _buildSettingCard(
                        title: 'Webhook Configuration',
                        subtitle: 'Set custom webhook for Add Card & Payments',
                        icon: Icons.webhook_outlined,
                        iconColor: _kAccentLight,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextField(
                              controller: appSettings.webhookUrlController,
                              onChanged: (val) => appSettings.updateWebhook(val),
                              style: const TextStyle(color: _kTextPrimary, fontSize: 13),
                              decoration: InputDecoration(
                                labelText: 'Webhook URL',
                                labelStyle: const TextStyle(color: _kTextSecondary),
                                hintText: 'https://webhook.site/...',
                                hintStyle: TextStyle(color: _kTextSecondary.withValues(alpha: 0.5)),
                                filled: true,
                                fillColor: _kSurface,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(color: _kBorder),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(color: _kBorder),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: const BorderSide(color: _kAccent),
                                ),
                                suffixIcon: IconButton(
                                  icon: const Icon(Icons.clear, color: _kTextSecondary, size: 18),
                                  onPressed: () {
                                    appSettings.webhookUrlController.clear();
                                    appSettings.updateWebhook('');
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Empty uses default webhook',
                                    style: TextStyle(color: _kTextSecondary, fontSize: 11),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () {
                                    appSettings.webhookUrlController.text = _defaultWebhookUrl;
                                    appSettings.updateWebhook(_defaultWebhookUrl);
                                  },
                                  icon: const Icon(Icons.restore, size: 14),
                                  label: const Text('Reset Default', style: TextStyle(fontSize: 12)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ── Diagnostic Summary Card ─────────────────────
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _kCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _kBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.tune, color: _kAccent, size: 18),
                                SizedBox(width: 8),
                                Text(
                                  'Active Configurations',
                                  style: TextStyle(color: _kTextPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Divider(color: _kBorder, height: 1),
                            const SizedBox(height: 12),
                            _summaryRow('Environment', appSettings.useSandbox ? 'Sandbox (Test Key)' : 'Production (Live Key)'),
                            const SizedBox(height: 8),
                            _summaryRow('Merchant Key', appSettings.merchantKey),
                            const SizedBox(height: 8),
                            _summaryRow('Base URL Host', appSettings.useDevUrl ? 'dev-gateway.payorc.com' : 'gateway.payorc.com'),
                            const SizedBox(height: 8),
                            _summaryRow('Active Webhook', appSettings.webhookUrl),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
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
                  color: iconColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(color: _kTextPrimary, fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(color: _kTextSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: _kBorder, height: 1),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: _kTextSecondary, fontSize: 12)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(color: _kTextPrimary, fontSize: 12, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// SCROLLING ADD-CARD API RESPONSE SCREEN / SHEET
// ══════════════════════════════════════════════════════════════════════════════
class AddCardResponseSheet extends StatelessWidget {
  const AddCardResponseSheet({
    super.key,
    required this.response,
    this.card,
  });

  final Map<String, dynamic> response;
  final CardData? card;

  @override
  Widget build(BuildContext context) {
    final jsonString = const JsonEncoder.withIndent('  ').convert(response);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: _kBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: _kBorder, width: 1)),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: _kTextSecondary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _kGreen.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle_outline, color: _kGreen, size: 24),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add-Card API Response',
                        style: TextStyle(
                          color: _kTextPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Response payload from /sdk/add-card',
                        style: TextStyle(color: _kTextSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: _kTextSecondary),
                ),
              ],
            ),
          ),
          const Divider(color: _kBorder, height: 1),

          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Status Badge Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _kCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _kGreen.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: _kGreen,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'Status: 200 OK / SUCCESS',
                              style: TextStyle(
                                color: _kGreen,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          tooltip: 'Copy JSON',
                          icon: const Icon(Icons.copy_rounded, color: _kAccent, size: 20),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: jsonString));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('API response copied to clipboard!'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Key Details Summary Table
                  if (card != null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _kCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _kBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'TOKENIZED CARD DETAILS',
                            style: TextStyle(
                              color: _kTextSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _detailRow('Payment Token', (card!.paymentToken ?? '').isNotEmpty ? card!.paymentToken! : 'N/A', isBold: true),
                          const SizedBox(height: 8),
                          _detailRow('Masked Card Number', card!.maskedNumber),
                          if (card!.cardholderName.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            _detailRow('Cardholder Name', card!.cardholderName),
                          ],
                          if (card!.expiryMonth.isNotEmpty && card!.expiryYear.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            _detailRow('Expiry Date', '${card!.expiryMonth}/${card!.expiryYear}'),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Raw JSON Code Box
                  const Text(
                    'RAW JSON RESPONSE',
                    style: TextStyle(
                      color: _kTextSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _kSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _kBorder),
                    ),
                    child: SelectableText(
                      jsonString,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: Color(0xFF7DD3FC),
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // Bottom Action Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: _kSurface,
              border: Border(top: BorderSide(color: _kBorder)),
            ),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _kAccent,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, {bool isBold = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: _kTextSecondary, fontSize: 12)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: isBold ? _kGreen : _kTextPrimary,
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              fontFamily: isBold ? 'monospace' : null,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
