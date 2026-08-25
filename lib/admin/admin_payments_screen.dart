import 'package:flutter/material.dart';
import '../services/app_service.dart';

class AdminPaymentsScreen extends StatefulWidget {
  const AdminPaymentsScreen({super.key});

  @override
  State<AdminPaymentsScreen> createState() =>
      _AdminPaymentsScreenState();
}

class _AdminPaymentsScreenState
    extends State<AdminPaymentsScreen> {

  final List<String> _availableMethods = [
    'JazzCash',
    'EasyPaisa',
    'Raast',
    'Credit Card',
    'Debit Card',
    'Bank Transfer',
  ];

  Color _methodColor(String method) {
    switch (method) {
      case 'JazzCash': return Colors.red;
      case 'EasyPaisa': return Colors.green;
      case 'Raast': return Colors.teal;
      case 'Credit Card': return Colors.blue;
      case 'Debit Card': return Colors.purple;
      case 'Bank Transfer': return Colors.indigo;
      default: return Colors.orange;
    }
  }

  IconData _methodIcon(String method) {
    switch (method) {
      case 'JazzCash': return Icons.phone_android;
      case 'EasyPaisa': return Icons.phone_android;
      case 'Raast': return Icons.account_balance;
      case 'Credit Card': return Icons.credit_card;
      case 'Debit Card': return Icons.credit_card;
      case 'Bank Transfer': return Icons.account_balance;
      default: return Icons.payment;
    }
  }

  void _showAddMethodDialog({int? editIndex}) {
    Map<String, dynamic>? existing =
    editIndex != null
        ? globalAdminPaymentMethods[editIndex]
        : null;

    String selectedMethod =
        existing?['method'] ?? _availableMethods[0];
    final accountNameCtrl = TextEditingController(
        text: existing?['accountName'] ?? '');
    final accountNumberCtrl = TextEditingController(
        text: existing?['accountNumber'] ?? '');
    final instructionsCtrl = TextEditingController(
        text: existing?['instructions'] ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setS) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [

                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.orange[50],
                              borderRadius:
                              BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.payment,
                                color: Colors.orange,
                                size: 24),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            editIndex != null
                                ? 'Edit Payment Method'
                                : 'Add Payment Method',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Method dropdown
                      DropdownButtonFormField<String>(
                        initialValue: selectedMethod,
                        decoration: InputDecoration(
                          labelText: 'Payment Method',
                          prefixIcon: const Icon(
                              Icons.payment,
                              color: Colors.orange),
                          filled: true,
                          fillColor: Colors.grey[100],
                          border: OutlineInputBorder(
                            borderRadius:
                            BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items: _availableMethods.map((m) {
                          return DropdownMenuItem(
                            value: m,
                            child: Text(m),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setS(() => selectedMethod = val!);
                        },
                      ),

                      const SizedBox(height: 12),

                      // Account Name
                      TextField(
                        controller: accountNameCtrl,
                        decoration: InputDecoration(
                          labelText: 'Account Name',
                          hintText: 'e.g. FoodExpress PK',
                          prefixIcon: const Icon(
                              Icons.person_outline,
                              color: Colors.orange),
                          filled: true,
                          fillColor: Colors.grey[100],
                          border: OutlineInputBorder(
                            borderRadius:
                            BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Account Number
                      TextField(
                        controller: accountNumberCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'Account Number / IBAN',
                          hintText: 'e.g. 03001234567',
                          prefixIcon: const Icon(
                              Icons.numbers,
                              color: Colors.orange),
                          filled: true,
                          fillColor: Colors.grey[100],
                          border: OutlineInputBorder(
                            borderRadius:
                            BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Instructions
                      TextField(
                        controller: instructionsCtrl,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText:
                          'Instructions (optional)',
                          hintText:
                          'e.g. Order ID mention karo',
                          prefixIcon: const Icon(
                              Icons.info_outline,
                              color: Colors.orange),
                          filled: true,
                          fillColor: Colors.grey[100],
                          border: OutlineInputBorder(
                            borderRadius:
                            BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            if (accountNameCtrl.text
                                .trim()
                                .isEmpty ||
                                accountNumberCtrl.text
                                    .trim()
                                    .isEmpty) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Account name aur number required!'),
                                  backgroundColor:
                                  Colors.red,
                                ),
                              );
                              return;
                            }

                            Map<String, dynamic> method = {
                              'method': selectedMethod,
                              'accountName':
                              accountNameCtrl.text
                                  .trim(),
                              'accountNumber':
                              accountNumberCtrl.text
                                  .trim(),
                              'instructions':
                              instructionsCtrl.text
                                  .trim(),
                            };

                            setState(() {
                              if (editIndex != null) {
                                globalAdminPaymentMethods[
                                editIndex] = method;
                              } else {
                                globalAdminPaymentMethods
                                    .add(method);
                              }
                            });

                            Navigator.pop(context);
                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              SnackBar(
                                content: Text(
                                    '$selectedMethod ${editIndex != null ? 'updated' : 'added'}!'),
                                backgroundColor:
                                Colors.green,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            padding:
                            const EdgeInsets.symmetric(
                                vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            editIndex != null
                                ? 'Update Method'
                                : 'Add Method',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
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

  void _deleteMethod(int index) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.delete_outline,
                  color: Colors.red, size: 48),
              const SizedBox(height: 12),
              const Text('Delete Payment Method?',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          globalAdminPaymentMethods
                              .removeAt(index);
                        });
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red),
                      child: const Text('Delete',
                          style: TextStyle(
                              color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  double get _totalRevenue {
    return globalOrders
        .where((o) => o['status'] == 'Accepted')
        .fold(0.0,
            (sum, o) => sum + (o['total'] as double));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back,
              color: Colors.black87),
        ),
        title: const Text(
          'Payment Methods',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => _showAddMethodDialog(),
            icon: const Icon(Icons.add,
                color: Colors.orange, size: 28),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Revenue card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text('Total Revenue',
                      style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14)),
                  const SizedBox(height: 8),
                  Text(
                    formatPKR(_totalRevenue),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${globalOrders.length} total orders',
                    style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Payment Methods',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  '${globalAdminPaymentMethods.length} configured',
                  style: const TextStyle(
                      color: Colors.grey, fontSize: 13),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ✅ Cash on Delivery always available
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: Colors.orange[100]!),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.money,
                        color: Colors.orange, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text('Cash on Delivery',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.black87)),
                        Text('Har order pe available',
                            style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius:
                      BorderRadius.circular(8),
                    ),
                    child: const Text('Default',
                        style: TextStyle(
                            color: Colors.green,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            if (globalAdminPaymentMethods.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.payment,
                        size: 50, color: Colors.grey),
                    const SizedBox(height: 12),
                    const Text(
                      'Koi digital payment method nahi hai',
                      style: TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Add karein taake users digital payment kar sakein',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () =>
                          _showAddMethodDialog(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.add,
                          color: Colors.white),
                      label: const Text('Add Method',
                          style: TextStyle(
                              color: Colors.white)),
                    ),
                  ],
                ),
              )
            else
              ...globalAdminPaymentMethods
                  .asMap()
                  .entries
                  .map((entry) {
                int idx = entry.key;
                Map<String, dynamic> m = entry.value;
                Color color = _methodColor(m['method']);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color:
                          color.withValues(alpha: 0.1),
                          borderRadius:
                          BorderRadius.circular(12),
                        ),
                        child: Icon(
                            _methodIcon(m['method']),
                            color: color,
                            size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(m['method'],
                                style: const TextStyle(
                                    fontWeight:
                                    FontWeight.bold,
                                    fontSize: 14,
                                    color:
                                    Colors.black87)),
                            Text(m['accountName'],
                                style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12)),
                            Text(m['accountNumber'],
                                style: TextStyle(
                                    color: color,
                                    fontSize: 12,
                                    fontWeight:
                                    FontWeight.w500)),
                            if (m['instructions'] != null &&
                                m['instructions']
                                    .isNotEmpty)
                              Text(m['instructions'],
                                  style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 11)),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () =>
                            _showAddMethodDialog(
                                editIndex: idx),
                        icon: const Icon(
                            Icons.edit_outlined,
                            color: Colors.blue,
                            size: 20),
                      ),
                      IconButton(
                        onPressed: () =>
                            _deleteMethod(idx),
                        icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                            size: 20),
                      ),
                    ],
                  ),
                );
              }).toList(),

            const SizedBox(height: 20),

            // Order transactions
            if (globalOrders.isNotEmpty) ...[
              const Text(
                'Recent Transactions',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              ...globalOrders.reversed.map((order) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius:
                          BorderRadius.circular(12),
                        ),
                        child: const Icon(
                            Icons.receipt_long,
                            color: Colors.blue,
                            size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                                order['customer'] ?? '',
                                style: const TextStyle(
                                    fontWeight:
                                    FontWeight.bold,
                                    fontSize: 13,
                                    color:
                                    Colors.black87)),
                            Text(order['orderId'] ?? '',
                                style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 11)),
                            Text(
                                order['payment'] ??
                                    'N/A',
                                style: TextStyle(
                                    color:
                                    Colors.blue[700],
                                    fontSize: 12)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatPKR(order['total'] as double),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                                fontSize: 14),
                          ),
                          Container(
                            padding:
                            const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2),
                            decoration: BoxDecoration(
                              color: order['status'] ==
                                  'Accepted'
                                  ? Colors.green[50]
                                  : order['status'] ==
                                  'Declined'
                                  ? Colors.red[50]
                                  : Colors.orange[50],
                              borderRadius:
                              BorderRadius.circular(6),
                            ),
                            child: Text(
                              order['status'] ?? '',
                              style: TextStyle(
                                color: order['status'] ==
                                    'Accepted'
                                    ? Colors.green
                                    : order['status'] ==
                                    'Declined'
                                    ? Colors.red
                                    : Colors.orange,
                                fontSize: 10,
                                fontWeight:
                                FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddMethodDialog(),
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}