import 'package:flutter/material.dart';
import '../services/app_service.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() =>
      _AdminOrdersScreenState();
}

class _AdminOrdersScreenState
    extends State<AdminOrdersScreen> {

  String _selectedFilter = 'All';

  final List<String> _filters = [
    'All',
    'Pending',
    'Accepted',
    'Declined',
  ];

  List<Map<String, dynamic>> get _filtered {
    if (_selectedFilter == 'All') return globalOrders;
    return globalOrders
        .where((o) => o['status'] == _selectedFilter)
        .toList();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Pending': return Colors.orange;
      case 'Accepted': return Colors.green;
      case 'Declined': return Colors.red;
      default: return Colors.grey;
    }
  }

  void _updateStatus(int orderIndex, String status) {
    setState(() {
      globalOrders[orderIndex]['status'] = status;
      String orderId = globalOrders[orderIndex]['orderId'];
      for (var o in globalUserOrders) {
        if (o['orderId'] == orderId) {
          o['status'] = status == 'Accepted'
              ? 'On the way'
              : 'Cancelled';
          break;
        }
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'Order ${status == 'Accepted' ? 'accepted' : 'declined'}'),
        backgroundColor:
        status == 'Accepted' ? Colors.green : Colors.red,
      ),
    );
  }

  void _showOrderDetail(int orderIndex) {
    final order = globalOrders[orderIndex];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius:
        BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        order['orderId'] ?? '',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: _statusColor(
                            order['status'] ?? '')
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        order['status'] ?? '',
                        style: TextStyle(
                          color: _statusColor(
                              order['status'] ?? ''),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),

                _detailRow(Icons.person_outline,
                    'Customer', order['customer'] ?? ''),
                const SizedBox(height: 10),
                _detailRow(Icons.email_outlined, 'Email',
                    order['email'] ?? ''),
                const SizedBox(height: 10),
                _detailRow(Icons.fastfood, 'Items',
                    order['items'] ?? ''),
                const SizedBox(height: 10),
                _detailRow(Icons.location_on_outlined,
                    'Address', order['address'] ?? ''),
                const SizedBox(height: 10),
                _detailRow(Icons.payment, 'Payment',
                    order['payment'] ?? ''),

                if ((order['transactionId'] ?? '').isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _detailRow(Icons.receipt_long,
                      'Transaction ID',
                      order['transactionId'] ?? ''),
                ],
                if ((order['payerAccount'] ?? '').isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _detailRow(Icons.account_circle,
                      'Payer Account',
                      order['payerAccount'] ?? ''),
                ],

                const SizedBox(height: 10),
                _detailRow(
                  Icons.check_circle_outline,
                  'Payment Status',
                  (order['paymentDone'] == true)
                      ? 'Paid'
                      : 'Pay on Delivery',
                  valueColor: (order['paymentDone'] == true)
                      ? Colors.green
                      : Colors.orange,
                ),
                const SizedBox(height: 10),
                _detailRow(
                  Icons.attach_money,
                  'Total Amount',
                  'Rs ${(order['total'] as double).toStringAsFixed(2)}',
                  valueColor: Colors.orange,
                ),
                const SizedBox(height: 10),
                _detailRow(Icons.access_time, 'Time',
                    order['time'] ?? ''),

                const SizedBox(height: 20),

                if (order['status'] == 'Pending') ...[
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _updateStatus(
                                orderIndex, 'Accepted');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            padding:
                            const EdgeInsets.symmetric(
                                vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.check,
                              color: Colors.white),
                          label: const Text('Accept',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight:
                                  FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _updateStatus(
                                orderIndex, 'Declined');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            padding:
                            const EdgeInsets.symmetric(
                                vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.close,
                              color: Colors.white),
                          label: const Text('Decline',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight:
                                  FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () =>
                          Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ),
                ],

                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(
      IconData icon, String label, String value,
      {Color? valueColor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.orange, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      color: Colors.grey, fontSize: 12)),
              Text(value,
                  style: TextStyle(
                      color:
                      valueColor ?? Colors.black87,
                      fontSize: 14,
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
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
          'Orders',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [

          // Stats
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _miniStat('Total',
                    '${globalOrders.length}', Colors.blue),
                _miniStat(
                    'Pending',
                    '${globalOrders.where((o) => o['status'] == 'Pending').length}',
                    Colors.orange),
                _miniStat(
                    'Accepted',
                    '${globalOrders.where((o) => o['status'] == 'Accepted').length}',
                    Colors.green),
                _miniStat(
                    'Declined',
                    '${globalOrders.where((o) => o['status'] == 'Declined').length}',
                    Colors.red),
              ],
            ),
          ),

          // Filters
          Container(
            color: Colors.white,
            padding: const EdgeInsets.only(
                left: 16, right: 16, bottom: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filters.map((f) {
                  bool isSelected = _selectedFilter == f;
                  return Padding(
                    padding:
                    const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(
                              () => _selectedFilter = f),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.orange
                              : Colors.grey[100],
                          borderRadius:
                          BorderRadius.circular(20),
                        ),
                        child: Text(
                          f,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : Colors.grey,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Orders list
          Expanded(
            child: _filtered.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  const Icon(
                      Icons.receipt_long_outlined,
                      size: 60,
                      color: Colors.grey),
                  const SizedBox(height: 12),
                  Text(
                    'No ${_selectedFilter == 'All' ? '' : _selectedFilter} orders yet',
                    style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 16),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16),
              itemCount: _filtered.length,
              itemBuilder: (context, index) {
                final order = _filtered[index];
                final realIndex =
                globalOrders.indexOf(order);

                return GestureDetector(
                  onTap: () =>
                      _showOrderDetail(realIndex),
                  child: Container(
                    margin: const EdgeInsets.only(
                        bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                      BorderRadius.circular(16),
                      border: order['status'] ==
                          'Pending'
                          ? Border.all(
                          color: Colors.orange
                              .withValues(
                              alpha: 0.4),
                          width: 1.5)
                          : null,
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
                              order['orderId'] ?? '',
                              style: const TextStyle(
                                fontWeight:
                                FontWeight.bold,
                                fontSize: 13,
                                color: Colors.black87,
                              ),
                            ),
                            Container(
                              padding:
                              const EdgeInsets
                                  .symmetric(
                                  horizontal: 10,
                                  vertical: 4),
                              decoration: BoxDecoration(
                                color: _statusColor(
                                    order['status'] ??
                                        '')
                                    .withValues(
                                    alpha: 0.1),
                                borderRadius:
                                BorderRadius
                                    .circular(8),
                              ),
                              child: Text(
                                order['status'] ?? '',
                                style: TextStyle(
                                  color: _statusColor(
                                      order['status'] ??
                                          ''),
                                  fontWeight:
                                  FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        Row(
                          children: [
                            const Icon(
                                Icons.person_outline,
                                color: Colors.grey,
                                size: 14),
                            const SizedBox(width: 4),
                            Text(
                              order['customer'] ?? '',
                              style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13),
                            ),
                            const SizedBox(width: 12),
                            const Icon(Icons.access_time,
                                color: Colors.grey,
                                size: 14),
                            const SizedBox(width: 4),
                            Text(
                              order['time'] ?? '',
                              style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13),
                            ),
                          ],
                        ),

                        const SizedBox(height: 6),

                        Text(
                          order['items'] ?? '',
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 13,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 10),
                        const Divider(height: 1),
                        const SizedBox(height: 10),

                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment
                              .spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding:
                                  const EdgeInsets
                                      .symmetric(
                                      horizontal: 8,
                                      vertical: 3),
                                  decoration:
                                  BoxDecoration(
                                    color: Colors.blue[50],
                                    borderRadius:
                                    BorderRadius
                                        .circular(6),
                                  ),
                                  child: Text(
                                    order['payment'] ??
                                        '',
                                    style: const TextStyle(
                                      color: Colors.blue,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  (order['paymentDone'] ==
                                      true)
                                      ? Icons
                                      .check_circle
                                      : Icons.pending,
                                  color:
                                  (order['paymentDone'] ==
                                      true)
                                      ? Colors.green
                                      : Colors.orange,
                                  size: 16,
                                ),
                              ],
                            ),
                            Text(
                              'Rs ${(order['total'] as double).toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight:
                                FontWeight.bold,
                                color: Colors.orange,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),

                        if (order['status'] ==
                            'Pending') ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () =>
                                      _updateStatus(
                                          realIndex,
                                          'Accepted'),
                                  style: ElevatedButton
                                      .styleFrom(
                                    backgroundColor:
                                    Colors.green,
                                    padding:
                                    const EdgeInsets
                                        .symmetric(
                                        vertical:
                                        10),
                                    shape:
                                    RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius
                                          .circular(
                                          10),
                                    ),
                                  ),
                                  child: const Text(
                                    'Accept',
                                    style: TextStyle(
                                        color: Colors
                                            .white,
                                        fontWeight:
                                        FontWeight
                                            .bold),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () =>
                                      _updateStatus(
                                          realIndex,
                                          'Declined'),
                                  style: ElevatedButton
                                      .styleFrom(
                                    backgroundColor:
                                    Colors.red,
                                    padding:
                                    const EdgeInsets
                                        .symmetric(
                                        vertical:
                                        10),
                                    shape:
                                    RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius
                                          .circular(
                                          10),
                                    ),
                                  ),
                                  child: const Text(
                                    'Decline',
                                    style: TextStyle(
                                        color: Colors
                                            .white,
                                        fontWeight:
                                        FontWeight
                                            .bold),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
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

  Widget _miniStat(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color)),
          Text(label,
              style: const TextStyle(
                  color: Colors.grey, fontSize: 11)),
        ],
      ),
    );
  }
}