import 'package:flutter/material.dart';
import 'services/app_service.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() =>
      _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState
    extends State<PaymentMethodsScreen> {

  String _selectedMethod = '';

  final List<Map<String, dynamic>> _methods = [
    {
      'name': 'JazzCash',
      'icon': Icons.phone_android,
      'color': Colors.red,
      'desc': 'Mobile wallet',
      'fields': ['JazzCash Number'],
    },
    {
      'name': 'EasyPaisa',
      'icon': Icons.phone_android,
      'color': Colors.green,
      'desc': 'Mobile wallet',
      'fields': ['EasyPaisa Number'],
    },
    {
      'name': 'Credit Card',
      'icon': Icons.credit_card,
      'color': Colors.blue,
      'desc': 'Visa / Mastercard',
      'fields': [
        'Card Number',
        'Card Holder Name',
        'Expiry (MM/YY)',
        'CVV',
      ],
    },
    {
      'name': 'Debit Card',
      'icon': Icons.credit_card,
      'color': Colors.purple,
      'desc': 'Bank debit card',
      'fields': [
        'Card Number',
        'Card Holder Name',
        'Expiry (MM/YY)',
        'CVV',
      ],
    },
    {
      'name': 'Raast',
      'icon': Icons.account_balance,
      'color': Colors.teal,
      'desc': 'Instant bank transfer',
      'fields': ['Raast ID / IBAN'],
    },
    {
      'name': 'Cash on Delivery',
      'icon': Icons.money,
      'color': Colors.orange,
      'desc': 'Pay when you receive',
      'fields': [],
    },
  ];

  void _showDetailsDialog(Map<String, dynamic> method) {
    List<String> fields = method['fields'] as List<String>;

    // ✅ Cash on Delivery — no fields needed
    if (fields.isEmpty) {
      setState(() {
        _selectedMethod = method['name'];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${method['name']} selected!'),
          backgroundColor: Colors.green,
        ),
      );
      return;
    }

    // ✅ Pre-fill saved data
    Map<String, String>? saved =
    globalSavedPayments[method['name']];

    List<TextEditingController> controllers =
    fields.map((field) {
      String savedVal = saved?[field] ?? '';
      return TextEditingController(text: savedVal);
    }).toList();

    bool alreadySaved = saved != null;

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

                      // Header
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: (method['color']
                              as Color)
                                  .withValues(alpha: 0.1),
                              borderRadius:
                              BorderRadius.circular(12),
                            ),
                            child: Icon(
                              method['icon'],
                              color: method['color'],
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                method['name'],
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              if (alreadySaved)
                                const Text(
                                  '✅ Already saved',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Fields
                      ...fields
                          .asMap()
                          .entries
                          .map((entry) {
                        int i = entry.key;
                        String field = entry.value;
                        bool isSecret = field == 'CVV' ||
                            field == 'PIN';

                        return Padding(
                          padding: const EdgeInsets.only(
                              bottom: 12),
                          child: TextField(
                            controller: controllers[i],
                            obscureText: isSecret,
                            keyboardType: field
                                .contains('Number') ||
                                field == 'CVV'
                                ? TextInputType.number
                                : TextInputType.text,
                            decoration: InputDecoration(
                              labelText: field,
                              prefixIcon: Icon(
                                _fieldIcon(field),
                                color: Colors.grey,
                                size: 20,
                              ),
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

                      const SizedBox(height: 8),

                      // Buttons
                      Row(
                        children: [
                          // ✅ Save button
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                bool allFilled =
                                controllers.every((c) =>
                                c.text
                                    .trim()
                                    .isNotEmpty);
                                if (!allFilled) {
                                  ScaffoldMessenger.of(
                                      context)
                                      .showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          'Fill all fields'),
                                      backgroundColor:
                                      Colors.red,
                                    ),
                                  );
                                  return;
                                }

                                // ✅ Save globally
                                Map<String, String>
                                savedData = {};
                                for (int i = 0;
                                i < fields.length;
                                i++) {
                                  savedData[fields[i]] =
                                      controllers[i]
                                          .text
                                          .trim();
                                }
                                globalSavedPayments[
                                method['name']] = savedData;

                                setState(() {
                                  _selectedMethod =
                                  method['name'];
                                });
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        '${method['name']} saved & selected!'),
                                    backgroundColor:
                                    Colors.green,
                                  ),
                                );
                              },
                              style:
                              ElevatedButton.styleFrom(
                                backgroundColor:
                                Colors.orange,
                                padding:
                                const EdgeInsets.symmetric(
                                    vertical: 14),
                                shape:
                                RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(
                                      12),
                                ),
                              ),
                              child: const Text(
                                'Save & Select',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          // ✅ Delete saved
                          if (alreadySaved) ...[
                            const SizedBox(width: 10),
                            IconButton(
                              onPressed: () {
                                globalSavedPayments.remove(
                                    method['name']);
                                if (_selectedMethod ==
                                    method['name']) {
                                  setState(() {
                                    _selectedMethod = '';
                                  });
                                }
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        '${method['name']} removed'),
                                    backgroundColor:
                                    Colors.red,
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              tooltip: 'Remove saved',
                            ),
                          ],
                        ],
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

  IconData _fieldIcon(String field) {
    if (field.contains('Number')) return Icons.numbers;
    if (field.contains('Name')) return Icons.person_outline;
    if (field.contains('Expiry')) return Icons.date_range;
    if (field == 'CVV') return Icons.lock_outline;
    if (field.contains('IBAN') || field.contains('ID')) {
      return Icons.account_balance;
    }
    return Icons.edit;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: globalDarkMode
          ? Colors.grey[900]
          : Colors.grey[100],
      appBar: AppBar(
        backgroundColor: globalDarkMode
            ? Colors.grey[850]
            : Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Icon(
            Icons.arrow_back,
            color: globalDarkMode
                ? Colors.white
                : Colors.black87,
          ),
        ),
        title: Text(
          'Payment Methods',
          style: TextStyle(
            color: globalDarkMode
                ? Colors.white
                : Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        children: [

          // ✅ Selected Banner
          if (_selectedMethod.isNotEmpty)
            Container(
              color: Colors.green[50],
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Active: $_selectedMethod',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

          // Methods List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _methods.length,
              itemBuilder: (context, index) {
                final m = _methods[index];
                bool isSelected =
                    _selectedMethod == m['name'];
                bool isSaved = globalSavedPayments
                    .containsKey(m['name']);

                return GestureDetector(
                  onTap: () => _showDetailsDialog(m),
                  child: Container(
                    margin:
                    const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.orange
                          .withValues(alpha: 0.08)
                          : globalDarkMode
                          ? Colors.grey[850]
                          : Colors.white,
                      borderRadius:
                      BorderRadius.circular(16),
                      border: isSelected
                          ? Border.all(
                          color: Colors.orange,
                          width: 1.5)
                          : null,
                    ),
                    child: Row(
                      children: [

                        // Icon
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: (m['color'] as Color)
                                .withValues(alpha: 0.1),
                            borderRadius:
                            BorderRadius.circular(14),
                          ),
                          child: Icon(
                            m['icon'],
                            color: m['color'],
                            size: 26,
                          ),
                        ),

                        const SizedBox(width: 14),

                        // Name + desc
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    m['name'],
                                    style: TextStyle(
                                      fontWeight:
                                      FontWeight.bold,
                                      fontSize: 15,
                                      color: globalDarkMode
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  ),
                                  // ✅ Saved badge
                                  if (isSaved) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding:
                                      const EdgeInsets
                                          .symmetric(
                                          horizontal: 6,
                                          vertical: 2),
                                      decoration:
                                      BoxDecoration(
                                        color:
                                        Colors.green[50],
                                        borderRadius:
                                        BorderRadius
                                            .circular(6),
                                      ),
                                      child: const Text(
                                        'Saved',
                                        style: TextStyle(
                                          color: Colors.green,
                                          fontSize: 10,
                                          fontWeight:
                                          FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                isSaved &&
                                    (m['fields']
                                    as List)
                                        .isNotEmpty
                                    ? _maskedValue(
                                    m['name'])
                                    : m['desc'],
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Check or Arrow
                        isSelected
                            ? const Icon(
                          Icons.check_circle,
                          color: Colors.orange,
                          size: 24,
                        )
                            : Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.grey[400],
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Masked value for saved payment
  String _maskedValue(String methodName) {
    Map<String, String>? saved =
    globalSavedPayments[methodName];
    if (saved == null) return '';

    String firstKey = saved.keys.first;
    String val = saved[firstKey] ?? '';

    if (val.length > 4) {
      return '**** ${val.substring(val.length - 4)}';
    }
    return val;
  }
}