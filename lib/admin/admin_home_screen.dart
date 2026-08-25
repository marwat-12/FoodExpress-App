import 'package:flutter/material.dart';
import '../login_screen.dart';
import '../services/app_service.dart';
import 'admin_products_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_payments_screen.dart';
import 'admin_notifications_screen.dart';
import 'admin_support_screen.dart';
import 'admin_settings_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() =>
      _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {

  int get _pendingOrders =>
      globalOrders.where((o) => o['status'] == 'Pending').length;

  int get _totalOrders => globalOrders.length;

  double get _totalRevenue =>
      globalOrders
          .where((o) => o['status'] == 'Accepted')
          .fold(0.0, (sum, o) => sum + (o['total'] as double));

  int get _unreadSupport =>
      globalSupportTickets.fold(
          0, (sum, t) => sum + (t['unreadAdmin'] as int));

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Logout',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text(
            'Are you sure you want to logout from admin panel?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                    builder: (_) => const LoginScreen()),
                    (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Logout',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: CustomScrollView(
        slivers: [

          // ── Header ────────────────────────────────────
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: Colors.orange,
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                        const AdminSettingsScreen()),
                  ).then((_) => setState(() {}));
                },
                icon: const Icon(Icons.settings_outlined,
                    color: Colors.white),
              ),
              IconButton(
                onPressed: _showLogoutDialog,
                icon: const Icon(Icons.logout,
                    color: Colors.white),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFF8C00),
                      Color(0xFFFF5722),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                        20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Colors.white
                                    .withValues(alpha: 0.2),
                                borderRadius:
                                BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                  Icons.admin_panel_settings,
                                  color: Colors.white,
                                  size: 24),
                            ),
                            const SizedBox(width: 12),
                            const Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'FoodExpress',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight:
                                    FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Admin Panel',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Welcome back, Admin! 👋',
                          style: TextStyle(
                            color: Colors.white
                                .withValues(alpha: 0.9),
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          '${globalProducts.length} products · $_totalOrders orders',
                          style: TextStyle(
                            color: Colors.white
                                .withValues(alpha: 0.7),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── Stats Grid ─────────────────────────
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    childAspectRatio: 1.3, // ← FIXED (was 1.4)
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    children: [
                      _statCard(
                        title: 'Total Products',
                        value: '${globalProducts.length}',
                        icon: Icons.fastfood_rounded,
                        color: Colors.orange,
                        subtitle: 'In menu',
                      ),
                      _statCard(
                        title: 'Total Orders',
                        value: '$_totalOrders',
                        icon: Icons.receipt_long_rounded,
                        color: Colors.blue,
                        subtitle: 'All time',
                      ),
                      _statCard(
                        title: 'Pending',
                        value: '$_pendingOrders',
                        icon: Icons.pending_actions_rounded,
                        color: Colors.red,
                        subtitle: 'Need action',
                        highlight: _pendingOrders > 0,
                      ),
                      _statCard(
                        title: 'Revenue',
                        value: _totalRevenue >= 1000
                            ? 'Rs.${(_totalRevenue / 1000).toStringAsFixed(1)}K'
                            : 'Rs.${_totalRevenue.toStringAsFixed(0)}',
                        icon: Icons.account_balance_wallet_rounded,
                        color: Colors.green,
                        subtitle: 'Total earned',
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // ── Section Label ──────────────────────
                  const Text(
                    'Management',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ── Menu Cards ─────────────────────────
                  _menuCard(
                    title: 'Products & Menu',
                    subtitle: 'Add, edit, and manage food items',
                    icon: Icons.restaurant_menu_rounded,
                    iconBg: const Color(0xFFFFF3E0),
                    iconColor: Colors.orange,
                    badge: '${globalProducts.length} items',
                    badgeColor: Colors.orange,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                          const AdminProductsScreen()),
                    ).then((_) => setState(() {})),
                  ),

                  _menuCard(
                    title: 'Orders',
                    subtitle: 'Manage and process customer orders',
                    icon: Icons.shopping_bag_rounded,
                    iconBg: const Color(0xFFE3F2FD),
                    iconColor: Colors.blue,
                    badge: _pendingOrders > 0
                        ? '$_pendingOrders pending'
                        : '$_totalOrders total',
                    badgeColor: _pendingOrders > 0
                        ? Colors.red
                        : Colors.blue,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                          const AdminOrdersScreen()),
                    ).then((_) => setState(() {})),
                  ),

                  _menuCard(
                    title: 'Payment Methods',
                    subtitle: 'Configure digital payment accounts',
                    icon: Icons.payment_rounded,
                    iconBg: const Color(0xFFE8F5E9),
                    iconColor: Colors.green,
                    badge:
                    '${globalAdminPaymentMethods.length} configured',
                    badgeColor: Colors.green,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                          const AdminPaymentsScreen()),
                    ).then((_) => setState(() {})),
                  ),

                  _menuCard(
                    title: 'Notifications',
                    subtitle: 'Send announcements to all users',
                    icon: Icons.campaign_rounded,
                    iconBg: const Color(0xFFEDE7F6),
                    iconColor: Colors.purple,
                    badge: '',
                    badgeColor: Colors.purple,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                          const AdminNotificationsScreen()),
                    ).then((_) => setState(() {})),
                  ),

                  _menuCard(
                    title: 'Customer Support',
                    subtitle: 'Reply to user support tickets',
                    icon: Icons.support_agent_rounded,
                    iconBg: const Color(0xFFE0F7FA),
                    iconColor: Colors.teal,
                    badge: _unreadSupport > 0
                        ? '$_unreadSupport unread'
                        : '${globalSupportTickets.length} tickets',
                    badgeColor: _unreadSupport > 0
                        ? Colors.red
                        : Colors.teal,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                          const AdminSupportScreen()),
                    ).then((_) => setState(() {})),
                  ),

                  _menuCard(
                    title: 'Settings',
                    subtitle: 'Delivery charges, app configuration',
                    icon: Icons.tune_rounded,
                    iconBg: const Color(0xFFFCE4EC),
                    iconColor: Colors.pinkAccent,
                    badge: '',
                    badgeColor: Colors.pinkAccent,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                          const AdminSettingsScreen()),
                    ).then((_) => setState(() {})),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String subtitle,
    bool highlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12), // ← FIXED (was 16)
      decoration: BoxDecoration(
        color: highlight ? color.withValues(alpha: 0.08) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: highlight
            ? Border.all(
            color: color.withValues(alpha: 0.4), width: 1.5)
            : null,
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 36, // ← FIXED (was 38)
            height: 36, // ← FIXED (was 38)
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18), // ← FIXED (was 20)
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox( // ← FIXED: prevents overflow on any screen size
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 20, // ← FIXED (was 22)
                    fontWeight: FontWeight.bold,
                    color: highlight ? color : const Color(0xFF1A1A2E),
                  ),
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 11, // ← FIXED (was 12)
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis, // ← FIXED
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _menuCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String badge,
    required Color badgeColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 14),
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
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF9CA3AF),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (badge.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    color: badgeColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.grey[400], size: 14),
          ],
        ),
      ),
    );
  }
}