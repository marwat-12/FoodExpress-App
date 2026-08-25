// ignore_for_file: use_build_context_synchronously

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'services/app_service.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final double subtotal;
  final double discount;

  const CheckoutScreen({
    super.key,
    required this.subtotal,
    required this.discount,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _deliveryType = 'Standard';
  String _selectedPayment = 'Cash on Delivery';
  String? _selectedAddress;
  bool _contactless = false;

  @override
  void initState() {
    super.initState();
    if (globalAddresses.isNotEmpty) {
      _selectedAddress = (globalAddresses.firstWhere(
            (a) => a['isDefault'] == true,
        orElse: () => globalAddresses[0],
      ))['address'];
    }
  }

  // ─────────────────────────────────────────────────────────
  //  DELIVERY FEE / TOTAL
  // ─────────────────────────────────────────────────────────
  double get _currentDeliveryFee {
    if (!globalDeliveryEnabled) return 0;
    if (_deliveryType == 'Express') return globalExpressDeliveryCharge;
    if (globalFreeDeliveryAbove > 0 &&
        widget.subtotal >= globalFreeDeliveryAbove) {
      return 0;
    }
    return globalDeliveryCharge;
  }

  double get _finalTotal =>
      widget.subtotal + _currentDeliveryFee - widget.discount;

  // ─────────────────────────────────────────────────────────
  //  PAYMENT HELPERS
  // ─────────────────────────────────────────────────────────
  IconData _paymentIcon(String method) {
    switch (method) {
      case 'Cash on Delivery': return Icons.money;
      case 'JazzCash':         return Icons.phone_android;
      case 'EasyPaisa':        return Icons.phone_android;
      case 'Raast':            return Icons.account_balance;
      case 'Credit Card':
      case 'Debit Card':       return Icons.credit_card;
      default:                 return Icons.payment;
    }
  }

  Color _paymentColor(String method) {
    switch (method) {
      case 'Cash on Delivery': return Colors.orange;
      case 'JazzCash':         return Colors.red;
      case 'EasyPaisa':        return Colors.green;
      case 'Raast':            return Colors.teal;
      case 'Credit Card':      return Colors.blue;
      case 'Debit Card':       return Colors.purple;
      default:                 return Colors.blue;
    }
  }

  String _maskedValue(String methodName) {
    Map<String, String>? saved = globalSavedPayments[methodName];
    if (saved == null) return '';
    String val = saved[saved.keys.first] ?? '';
    if (val.length > 4) return '**** ${val.substring(val.length - 4)}';
    return val;
  }

  // Admin-allowed methods (Cash on Delivery + jo admin ne set kiye)
  List<String> get _adminAllowedMethods => [
    'Cash on Delivery',
    ...globalAdminPaymentMethods.map((m) => m['method'] as String),
  ];

  //  User ke saved methods mein se sirf admin-allowed
  List<String> get _allowedSavedMethods => globalSavedPayments.keys
      .where((m) => _adminAllowedMethods.contains(m))
      .toList();

  // ─────────────────────────────────────────────────────────
  //  ADD ADDRESS DIALOG
  // ─────────────────────────────────────────────────────────
  void _showAddAddressDialog() {
    final TextEditingController ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.add_location_alt,
                        color: Colors.orange, size: 22),
                  ),
                  const SizedBox(width: 12),
                  const Text('Add New Address',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87)),
                ],
              ),
              const SizedBox(height: 20),
              TextField(
                controller: ctrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Full Address',
                  hintText: 'e.g. House 5, Street 3, Gulshan, Karachi',
                  prefixIcon: const Icon(Icons.location_on, color: Colors.orange),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    String addr = ctrl.text.trim();
                    if (addr.isEmpty) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter an address'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    bool isFirst = globalAddresses.isEmpty;
                    globalAddresses.add({
                      'label': addr.length > 25
                          ? '${addr.substring(0, 25)}...'
                          : addr,
                      'address': addr,
                      'type': 'Other',
                      'isDefault': isFirst,
                    });
                    setState(() => _selectedAddress = addr);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Address saved to your profile!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Save & Use This Address',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────
  //  ADD PAYMENT DIALOG — sirf admin-allowed methods
  // ─────────────────────────────────────────────────────────
  void _showAddPaymentDialog() {
    // ✅ Sirf woh methods jo admin ne enable kiye hain
    final List<Map<String, dynamic>> allMethods = [
      {'name': 'JazzCash',    'icon': Icons.phone_android, 'color': Colors.red,    'fields': ['JazzCash Number']},
      {'name': 'EasyPaisa',   'icon': Icons.phone_android, 'color': Colors.green,  'fields': ['EasyPaisa Number']},
      {'name': 'Credit Card', 'icon': Icons.credit_card,   'color': Colors.blue,   'fields': ['Card Number', 'Card Holder Name', 'Expiry (MM/YY)', 'CVV']},
      {'name': 'Debit Card',  'icon': Icons.credit_card,   'color': Colors.purple, 'fields': ['Card Number', 'Card Holder Name', 'Expiry (MM/YY)', 'CVV']},
      {'name': 'Raast',       'icon': Icons.account_balance,'color': Colors.teal,  'fields': ['Raast ID / IBAN']},
    ];

    // ✅ Filter: sirf admin-allowed
    final List<String> adminNames = globalAdminPaymentMethods
        .map((m) => m['method'] as String)
        .toList();
    final List<Map<String, dynamic>> filteredMethods = allMethods
        .where((m) => adminNames.contains(m['name']))
        .toList();

    if (filteredMethods.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Admin has not enabled any digital payment methods'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    String? pickedMethod;
    List<TextEditingController> fieldControllers = [];

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setS) {
            Map<String, dynamic>? methodData = pickedMethod != null
                ? filteredMethods.firstWhere((m) => m['name'] == pickedMethod)
                : null;

            if (pickedMethod != null &&
                fieldControllers.length !=
                    (methodData!['fields'] as List).length) {
              fieldControllers = (methodData['fields'] as List<String>)
                  .map((_) => TextEditingController())
                  .toList();
            }

            return Dialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // header
                      Row(
                        children: [
                          Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.add_card,
                                color: Colors.blue, size: 22),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text('Add Payment Method',
                                style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // ✅ Admin allowed label
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.verified,
                                color: Colors.green, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              'Admin accepts: ${adminNames.join(', ')}',
                              style: const TextStyle(
                                  color: Colors.green,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      const Text('Select method:',
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: Colors.black87)),
                      const SizedBox(height: 10),

                      // method chips
                      Wrap(
                        spacing: 8, runSpacing: 8,
                        children: filteredMethods.map((m) {
                          bool isSel = pickedMethod == m['name'];
                          Color c = m['color'] as Color;
                          return GestureDetector(
                            onTap: () => setS(() {
                              pickedMethod = m['name'];
                              fieldControllers = [];
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSel
                                    ? c.withValues(alpha: 0.12)
                                    : Colors.grey[100],
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSel ? c : Colors.transparent,
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(m['icon'] as IconData,
                                      color: c, size: 16),
                                  const SizedBox(width: 6),
                                  Text(m['name'],
                                      style: TextStyle(
                                          color:
                                          isSel ? c : Colors.black87,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12)),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      // fields
                      if (pickedMethod != null) ...[
                        const SizedBox(height: 20),
                        const Divider(),
                        const SizedBox(height: 12),
                        ...(methodData!['fields'] as List<String>)
                            .asMap()
                            .entries
                            .map((entry) {
                          int i = entry.key;
                          String field = entry.value;
                          bool isSecret =
                              field == 'CVV' || field == 'PIN';
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: TextField(
                              controller: fieldControllers[i],
                              obscureText: isSecret,
                              keyboardType:
                              field.contains('Number') ||
                                  field == 'CVV'
                                  ? TextInputType.number
                                  : TextInputType.text,
                              decoration: InputDecoration(
                                labelText: field,
                                filled: true,
                                fillColor: Colors.grey[100],
                                border: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ],

                      const SizedBox(height: 8),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: pickedMethod == null
                              ? null
                              : () {
                            bool allFilled = fieldControllers.every(
                                    (c) => c.text.trim().isNotEmpty);
                            if (!allFilled) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                const SnackBar(
                                  content: Text('Fill all fields'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                            List<String> fields =
                            methodData!['fields'] as List<String>;
                            Map<String, String> savedData = {};
                            for (int i = 0; i < fields.length; i++) {
                              savedData[fields[i]] =
                                  fieldControllers[i].text.trim();
                            }
                            globalSavedPayments[pickedMethod!] =
                                savedData;
                            setState(
                                    () => _selectedPayment = pickedMethod!);
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    '$pickedMethod saved & selected!'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            disabledBackgroundColor: Colors.grey[300],
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(12)),
                          ),
                          child: const Text('Save & Select',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ─────────────────────────────────────────────────────────
  //  CHANGE PAYMENT BOTTOM SHEET — sirf admin-allowed
  // ─────────────────────────────────────────────────────────
  void _showChangePayment() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24, right: 24, top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Select Payment Method',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87)),
              const SizedBox(height: 4),

              // ✅ Admin allowed info
              if (globalAdminPaymentMethods.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.verified,
                          color: Colors.green, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        'Accepted: ${globalAdminPaymentMethods.map((m) => m['method']).join(', ')}',
                        style: const TextStyle(
                            color: Colors.green,
                            fontSize: 11,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),

              // ✅ Cash on Delivery hamesha
              _paymentOptionTile(
                method: 'Cash on Delivery',
                subtitle: 'Pay when you receive your order',
                icon: Icons.money,
                color: Colors.orange,
              ),

              // ✅ Sirf admin-allowed saved methods
              if (_allowedSavedMethods.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text('YOUR SAVED METHODS',
                      style: TextStyle(
                          color: Colors.grey,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1)),
                ),
                ..._allowedSavedMethods.map((method) {
                  String masked = _maskedValue(method);
                  return _paymentOptionTile(
                    method: method,
                    subtitle: masked.isNotEmpty
                        ? '$method • $masked'
                        : 'Saved $method',
                    icon: _paymentIcon(method),
                    color: _paymentColor(method),
                  );
                }),
              ],

              // ✅ Agar saved nahi lekin admin ne methods set kiye
              if (_allowedSavedMethods.isEmpty &&
                  globalAdminPaymentMethods.isNotEmpty)
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange[200]!),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline,
                          color: Colors.orange, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Add ${globalAdminPaymentMethods.map((m) => m['method']).join(' or ')} to pay digitally',
                          style: const TextStyle(
                              color: Colors.orange,
                              fontSize: 12,
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),

              // ✅ Add New — sirf tab dikhao jab admin ne methods set kiye hon
              if (globalAdminPaymentMethods.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    _showAddPaymentDialog();
                  },
                  child: Container(
                    margin: const EdgeInsets.only(top: 4, bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: Colors.blue[200]!, width: 1),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_card,
                            color: Colors.blue[700], size: 18),
                        const SizedBox(width: 8),
                        Text('Add New Payment Method',
                            style: TextStyle(
                                color: Colors.blue[700],
                                fontWeight: FontWeight.w600,
                                fontSize: 13)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _paymentOptionTile({
    required String method,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    bool isSel = _selectedPayment == method;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedPayment = method);
        Navigator.pop(context);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSel ? color.withValues(alpha: 0.08) : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSel ? color : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(method,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Colors.black87)),
                  Text(subtitle,
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            Icon(
              isSel
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: isSel ? color : Colors.grey,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────
  //  PLACE ORDER
  // ─────────────────────────────────────────────────────────
  void _handlePlaceOrder() {
    if (_selectedAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select or add a delivery address'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // ✅ Check: selected payment admin-allowed hai?
    if (!_adminAllowedMethods.contains(_selectedPayment)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              '$_selectedPayment is not accepted. Please select an allowed method.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedPayment == 'Cash on Delivery') {
      _processOrder(transactionRef: '', userPaymentAccount: '');
    } else {
      if (globalSavedPayments.containsKey(_selectedPayment)) {
        Map<String, String> saved = globalSavedPayments[_selectedPayment]!;
        String accountValue = saved[saved.keys.first] ?? '';
        _showDigitalPaymentSheet(prefillAccount: accountValue);
      } else {
        _showDigitalPaymentSheet();
      }
    }
  }

  void _showDigitalPaymentSheet({String prefillAccount = ''}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return _DigitalPaymentSheet(
          method: _selectedPayment,
          amount: _finalTotal,
          prefillAccount: prefillAccount,
          onPaymentConfirmed: (String userAccount) {
            _processOrder(
              transactionRef:
              'TXN-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
              userPaymentAccount: userAccount,
            );
          },
        );
      },
    );
  }

  void _processOrder({
    required String transactionRef,
    required String userPaymentAccount,
  }) {
    String itemsSummary = globalCart.map((item) {
      String v = '';
      if ((item['size'] ?? '').isNotEmpty) v += item['size'];
      if ((item['flavor'] ?? '').isNotEmpty) {
        v += v.isNotEmpty ? '/${item['flavor']}' : item['flavor'];
      }
      return '${item['quantity']}x ${item['name']}${v.isNotEmpty ? ' ($v)' : ''}';
    }).join(', ');

    String orderId = generateOrderId();
    int estimatedMins = _deliveryType == 'Express' ? 15 : 30;

    globalOrders.add({
      'orderId': orderId,
      'customer': globalUserName.isNotEmpty
          ? globalUserName
          : globalUserEmail.split('@')[0],
      'email': globalUserEmail,
      'items': itemsSummary,
      'total': _finalTotal,
      'status': 'Pending',
      'time': currentTime(),
      'payment': _selectedPayment,
      'transactionRef': transactionRef,
      'userPaymentAccount': userPaymentAccount,
      'paymentDone': _selectedPayment != 'Cash on Delivery',
      'address': _selectedAddress ?? 'No address',
      'deliveryType': _deliveryType,
      'contactless': _contactless,
    });

    globalUserOrders.insert(0, {
      'orderId': orderId,
      'items': itemsSummary,
      'total': formatPKR(_finalTotal),
      'status': 'Preparing',
      'date': currentTime(),
      'payment': _selectedPayment,
      'estimatedMinutes': estimatedMins,
    });

    globalOrdersCount++;
    globalCart.clear();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => OrderSuccessScreen(
          orderId: orderId,
          totalPaid: _finalTotal,
          estimatedMinutes: estimatedMins,
          paymentMethod: _selectedPayment,
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────
  //  BUILD
  // ─────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: Colors.black87),
        ),
        title: const Text('Checkout',
            style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Column(
          children: [

            // ── Delivery Address ─────────────────────────
            _sectionCard(
              title: 'Delivery Address',
              icon: Icons.location_on,
              child: Column(
                children: [
                  if (globalAddresses.isEmpty)
                    _warningBox('No address saved. Add one below.')
                  else
                    ...globalAddresses.map((addr) {
                      bool isSel = _selectedAddress == addr['address'];
                      return GestureDetector(
                        onTap: () => setState(
                                () => _selectedAddress = addr['address']),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSel
                                ? Colors.orange[50]
                                : Colors.grey[100],
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSel
                                  ? Colors.orange
                                  : Colors.transparent,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.location_on,
                                  color: isSel
                                      ? Colors.orange
                                      : Colors.grey,
                                  size: 16),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(addr['address'],
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: isSel
                                            ? Colors.orange
                                            : Colors.black87,
                                        fontWeight: isSel
                                            ? FontWeight.w600
                                            : FontWeight.normal)),
                              ),
                              if (addr['isDefault'] == true)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.green[50],
                                    borderRadius:
                                    BorderRadius.circular(6),
                                  ),
                                  child: const Text('Default',
                                      style: TextStyle(
                                          color: Colors.green,
                                          fontSize: 10)),
                                ),
                              if (isSel)
                                const Icon(Icons.check_circle,
                                    color: Colors.orange, size: 16),
                            ],
                          ),
                        ),
                      );
                    }).toList(),

                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _showAddAddressDialog,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: Colors.orange[200]!, width: 1),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_location_alt,
                              color: Colors.orange[700], size: 18),
                          const SizedBox(width: 8),
                          Text('Add New Address',
                              style: TextStyle(
                                  color: Colors.orange[700],
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── Delivery Type ────────────────────────────
            if (globalDeliveryEnabled)
              _sectionCard(
                title: 'Delivery Type',
                icon: Icons.delivery_dining,
                child: Column(
                  children: [
                    _deliveryTile(
                      type: 'Standard',
                      subtitle: '30–45 minutes',
                      price: globalFreeDeliveryAbove > 0 &&
                          widget.subtotal >= globalFreeDeliveryAbove
                          ? 'Free'
                          : formatPKR(globalDeliveryCharge),
                      icon: Icons.delivery_dining,
                    ),
                    const SizedBox(height: 8),
                    _deliveryTile(
                      type: 'Express',
                      subtitle: '10–15 minutes',
                      price: formatPKR(globalExpressDeliveryCharge),
                      icon: Icons.flash_on,
                    ),
                    const SizedBox(height: 8),
                    _deliveryTile(
                      type: 'Schedule',
                      subtitle: 'Choose your time',
                      price: '',
                      icon: Icons.schedule,
                    ),
                  ],
                ),
              ),

            if (globalDeliveryEnabled) const SizedBox(height: 12),

            // ── Payment Method ───────────────────────────
            _sectionCard(
              title: 'Payment Method',
              icon: Icons.payment,
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46, height: 46,
                        decoration: BoxDecoration(
                          color: _paymentColor(_selectedPayment)
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(_paymentIcon(_selectedPayment),
                            color: _paymentColor(_selectedPayment),
                            size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_selectedPayment,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.black87)),
                            if (globalSavedPayments
                                .containsKey(_selectedPayment))
                              Text(_maskedValue(_selectedPayment),
                                  style: const TextStyle(
                                      color: Colors.grey, fontSize: 12))
                            else
                              Text(
                                _selectedPayment == 'Cash on Delivery'
                                    ? 'Pay when you receive'
                                    : 'Tap Change to select',
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 12),
                              ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: _showChangePayment,
                        child: const Text('Change',
                            style: TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  // ✅ Admin accepted methods info
                  if (globalAdminPaymentMethods.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.verified,
                              color: Colors.green, size: 13),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Accepted: Cash on Delivery, ${globalAdminPaymentMethods.map((m) => m['method']).join(', ')}',
                              style: const TextStyle(
                                  color: Colors.green,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── Order Summary ────────────────────────────
            _sectionCard(
              title: 'Order Summary',
              icon: Icons.receipt_long,
              child: Column(
                children: [
                  _summRow('Subtotal', formatPKR(widget.subtotal)),
                  const SizedBox(height: 8),
                  _summRow(
                    'Delivery Fee',
                    !globalDeliveryEnabled
                        ? 'N/A'
                        : _currentDeliveryFee == 0
                        ? 'Free'
                        : formatPKR(_currentDeliveryFee),
                    color:
                    _currentDeliveryFee == 0 ? Colors.green : null,
                  ),
                  if (widget.discount > 0) ...[
                    const SizedBox(height: 8),
                    _summRow('Discount',
                        '-${formatPKR(widget.discount)}',
                        color: Colors.green),
                  ],
                  const Divider(height: 20),
                  _summRow('Total', formatPKR(_finalTotal),
                      isBold: true),
                  if (globalFreeDeliveryAbove > 0 &&
                      _currentDeliveryFee == 0) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.local_shipping,
                              color: Colors.green, size: 16),
                          const SizedBox(width: 8),
                          Text('You got free delivery!',
                              style: TextStyle(
                                  color: Colors.green[700],
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── Contactless ──────────────────────────────
            _sectionCard(
              title: 'Delivery Preference',
              icon: Icons.contactless,
              child: Row(
                children: [
                  Checkbox(
                    value: _contactless,
                    activeColor: Colors.orange,
                    onChanged: (val) =>
                        setState(() => _contactless = val!),
                  ),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Contactless Delivery',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: Colors.black87)),
                        Text('Leave order at your door — no contact',
                            style: TextStyle(
                                color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      bottomSheet: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _handlePlaceOrder,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 16),
                const Text('Place Order',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(formatPKR(_finalTotal),
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────
  //  HELPER WIDGETS
  // ─────────────────────────────────────────────────────────
  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.orange, size: 16),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.black87)),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _warningBox(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber,
              color: Colors.orange, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message,
                style: const TextStyle(
                    color: Colors.orange, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _deliveryTile({
    required String type,
    required String subtitle,
    required String price,
    required IconData icon,
  }) {
    bool isSel = _deliveryType == type;
    return GestureDetector(
      onTap: () => setState(() => _deliveryType = type),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSel ? Colors.orange[50] : Colors.grey[100],
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSel ? Colors.orange : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(icon,
                color: isSel ? Colors.orange : Colors.grey, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(type,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color:
                          isSel ? Colors.orange : Colors.black87)),
                  Text(subtitle,
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            if (price.isNotEmpty)
              Text(price,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color:
                      isSel ? Colors.orange : Colors.black87)),
            const SizedBox(width: 8),
            if (type == 'Schedule')
              const Icon(Icons.arrow_forward_ios,
                  color: Colors.grey, size: 14)
            else
              Icon(
                isSel
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: isSel ? Colors.orange : Colors.grey,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _summRow(String label, String value,
      {bool isBold = false, Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
                fontWeight:
                isBold ? FontWeight.bold : FontWeight.normal)),
        Text(value,
            style: TextStyle(
                color: color ?? Colors.black87,
                fontSize: 14,
                fontWeight:
                isBold ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  DIGITAL PAYMENT OTP SHEET
// ─────────────────────────────────────────────────────────────
class _DigitalPaymentSheet extends StatefulWidget {
  final String method;
  final double amount;
  final String prefillAccount;
  final Function(String userAccount) onPaymentConfirmed;

  const _DigitalPaymentSheet({
    required this.method,
    required this.amount,
    required this.onPaymentConfirmed,
    this.prefillAccount = '',
  });

  @override
  State<_DigitalPaymentSheet> createState() =>
      _DigitalPaymentSheetState();
}

class _DigitalPaymentSheetState
    extends State<_DigitalPaymentSheet> {
  late final TextEditingController _phoneCtrl;
  final TextEditingController _pinCtrl = TextEditingController();

  String _generatedPin = '';
  bool _pinSent = false;
  int _secondsLeft = 60;
  Timer? _timer;
  bool _expired = false;

  @override
  void initState() {
    super.initState();
    _phoneCtrl = TextEditingController(text: widget.prefillAccount);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _phoneCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  void _sendPin() {
    if (_phoneCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Please enter your ${widget.method} mobile number'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    _generatedPin = (1000 + Random().nextInt(9000)).toString();
    setState(() {
      _pinSent = true;
      _secondsLeft = 60;
      _expired = false;
      _pinCtrl.clear();
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (mounted) {
        setState(() {
          if (_secondsLeft > 0) {
            _secondsLeft--;
          } else {
            _expired = true;
            t.cancel();
          }
        });
      }
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60, height: 60,
                decoration: BoxDecoration(
                    color: Colors.green[50],
                    shape: BoxShape.circle),
                child: const Icon(Icons.sms,
                    color: Colors.green, size: 30),
              ),
              const SizedBox(height: 16),
              const Text('Verification PIN',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87)),
              const SizedBox(height: 8),
              Text('PIN sent to ${_phoneCtrl.text}',
                  style: const TextStyle(
                      color: Colors.grey, fontSize: 13),
                  textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.orange[300]!),
                ),
                child: Column(
                  children: [
                    const Text('Your PIN',
                        style: TextStyle(
                            color: Colors.orange,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Text(_generatedPin,
                        style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                            letterSpacing: 10)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text('Valid for 60 seconds',
                  style: TextStyle(
                      color: Colors.grey[500], fontSize: 11)),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(
                        vertical: 12),
                  ),
                  child: const Text('Got it, I will enter PIN',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _verifyPin() {
    if (_pinCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the 4-digit PIN'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_pinCtrl.text.trim() == _generatedPin) {
      _timer?.cancel();
      Navigator.pop(context);
      widget.onPaymentConfirmed(_phoneCtrl.text.trim());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Incorrect PIN. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.payment,
                    color: Colors.blue, size: 24),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pay with ${widget.method}',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87)),
                  Text('Amount: ${formatPKR(widget.amount)}',
                      style: const TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          if (!_pinSent) ...[
            if (widget.prefillAccount.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green[200]!),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle,
                        color: Colors.green, size: 16),
                    const SizedBox(width: 8),
                    Text('Using saved ${widget.method} account',
                        style: const TextStyle(
                            color: Colors.green,
                            fontSize: 12,
                            fontWeight: FontWeight.w500)),
                  ],
                ),
              ),

            Text('Confirm your ${widget.method} number:',
                style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Colors.black87)),
            const SizedBox(height: 12),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Your ${widget.method} Number',
                hintText: 'e.g. 03001234567',
                prefixIcon:
                const Icon(Icons.phone, color: Colors.orange),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _sendPin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding:
                  const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Send Verification PIN',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
              ),
            ),
          ] else ...[
            Text('PIN sent to ${_phoneCtrl.text}',
                style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Colors.black87)),
            const SizedBox(height: 4),
            const Text('Enter the 4-digit PIN to confirm payment:',
                style:
                TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 14),

            if (!_expired)
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: _secondsLeft <= 10
                      ? Colors.red[50]
                      : Colors.green[50],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.timer,
                        color: _secondsLeft <= 10
                            ? Colors.red
                            : Colors.green,
                        size: 18),
                    const SizedBox(width: 8),
                    Text('Time remaining: $_secondsLeft seconds',
                        style: TextStyle(
                            color: _secondsLeft <= 10
                                ? Colors.red
                                : Colors.green,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.error_outline,
                        color: Colors.red, size: 18),
                    SizedBox(width: 8),
                    Text('PIN expired. Please request a new one.',
                        style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ],
                ),
              ),

            const SizedBox(height: 14),

            if (!_expired) ...[
              TextField(
                controller: _pinCtrl,
                keyboardType: TextInputType.number,
                maxLength: 4,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 12),
                decoration: InputDecoration(
                  hintText: '----',
                  counterText: '',
                  hintStyle: TextStyle(
                      color: Colors.grey[300],
                      fontSize: 28,
                      letterSpacing: 12),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _verifyPin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(
                        vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.verified,
                      color: Colors.white, size: 20),
                  label: const Text('Verify PIN & Place Order',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15)),
                ),
              ),
            ],

            const SizedBox(height: 10),
            Center(
              child: TextButton.icon(
                onPressed: () => setState(() {
                  _pinSent = false;
                  _expired = false;
                  _pinCtrl.clear();
                  _timer?.cancel();
                }),
                icon: const Icon(Icons.refresh,
                    color: Colors.orange, size: 18),
                label: const Text('Resend PIN',
                    style: TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}