import 'package:flutter/material.dart';
import 'services/app_service.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() =>
      _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _selectedTab = 'Ongoing';

  void _showRatingDialog(String restaurant) {
    int selectedStars = 0;
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setS) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Rate your order',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      restaurant,
                      style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.center,
                      children:
                      List.generate(5, (index) {
                        return GestureDetector(
                          onTap: () {
                            setS(() {
                              selectedStars = index + 1;
                            });
                          },
                          child: Icon(
                            index < selectedStars
                                ? Icons.star
                                : Icons.star_border,
                            color: Colors.orange,
                            size: 36,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context)
                              .showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'Thanks for rating!'),
                              backgroundColor:
                              Colors.green,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(12),
                          ),
                          padding:
                          const EdgeInsets.symmetric(
                              vertical: 14),
                        ),
                        child: const Text(
                          'Submit',
                          style: TextStyle(
                              color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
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
        automaticallyImplyLeading: false,
        title: Text(
          'My Orders',
          style: TextStyle(
            color: globalDarkMode
                ? Colors.white
                : Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [

          // Tab Bar
          Container(
            color: globalDarkMode
                ? Colors.grey[850]
                : Colors.white,
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 12),
            child: Row(
              children: ['Ongoing', 'History']
                  .map((tab) {
                bool isSelected = _selectedTab == tab;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedTab = tab;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 4),
                      padding: const EdgeInsets.symmetric(
                          vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.orange
                            : globalDarkMode
                            ? Colors.grey[800]
                            : Colors.grey[100],
                        borderRadius:
                        BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          tab,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : Colors.grey,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Orders List
          Expanded(
            child: globalUserOrders.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 80,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No orders yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: globalDarkMode
                          ? Colors.white
                          : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Your orders will appear here',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: globalUserOrders
                  .where((o) => _selectedTab ==
                  'Ongoing'
                  ? o['status'] == 'Preparing' ||
                  o['status'] == 'On the way'
                  : o['status'] == 'Delivered' ||
                  o['status'] == 'Cancelled')
                  .length,
              itemBuilder: (context, index) {
                List filtered = globalUserOrders
                    .where((o) => _selectedTab ==
                    'Ongoing'
                    ? o['status'] ==
                    'Preparing' ||
                    o['status'] ==
                        'On the way'
                    : o['status'] ==
                    'Delivered' ||
                    o['status'] ==
                        'Cancelled')
                    .toList();

                final order = filtered[index];

                return Container(
                  margin:
                  const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: globalDarkMode
                        ? Colors.grey[850]
                        : Colors.white,
                    borderRadius:
                    BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [

                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment
                            .spaceBetween,
                        children: [
                          Text(
                            order['restaurant'] ?? '',
                            style: TextStyle(
                              fontWeight:
                              FontWeight.bold,
                              fontSize: 15,
                              color: globalDarkMode
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                          ),
                          Container(
                            padding:
                            const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4),
                            decoration: BoxDecoration(
                              color: _statusColor(
                                  order['status'])
                                  .withValues(
                                  alpha: 0.1),
                              borderRadius:
                              BorderRadius.circular(
                                  8),
                            ),
                            child: Text(
                              order['status'] ?? '',
                              style: TextStyle(
                                color: _statusColor(
                                    order['status']),
                                fontWeight:
                                FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Text(
                        order['items'] ?? '',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment
                            .spaceBetween,
                        children: [
                          Text(
                            order['total'] ?? '',
                            style: const TextStyle(
                              fontWeight:
                              FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                          Text(
                            order['date'] ??
                                order['time'] ??
                                '',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),

                      if (_selectedTab == 'History')
                        ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    ScaffoldMessenger.of(
                                        context)
                                        .showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Added to cart!'),
                                        backgroundColor:
                                        Colors.orange,
                                      ),
                                    );
                                  },
                                  style: ElevatedButton
                                      .styleFrom(
                                    backgroundColor:
                                    Colors.orange,
                                    shape:
                                    RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius
                                          .circular(10),
                                    ),
                                    padding:
                                    const EdgeInsets
                                        .symmetric(
                                        vertical: 10),
                                  ),
                                  child: const Text(
                                    'Reorder',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight:
                                      FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: order[
                                  'status'] ==
                                      'Delivered'
                                      ? () =>
                                      _showRatingDialog(
                                          order[
                                          'restaurant'])
                                      : null,
                                  style: OutlinedButton
                                      .styleFrom(
                                    side: const BorderSide(
                                        color:
                                        Colors.orange),
                                    shape:
                                    RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius
                                          .circular(10),
                                    ),
                                    padding:
                                    const EdgeInsets
                                        .symmetric(
                                        vertical: 10),
                                  ),
                                  child: const Text(
                                    'Rate Order',
                                    style: TextStyle(
                                        color:
                                        Colors.orange),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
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

  Color _statusColor(String? status) {
    switch (status) {
      case 'Preparing':
        return Colors.orange;
      case 'On the way':
        return Colors.blue;
      case 'Delivered':
        return Colors.green;
      case 'Cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}