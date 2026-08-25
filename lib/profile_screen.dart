import 'dart:io';
import 'package:flutter/material.dart';
import 'services/app_service.dart';
import 'login_screen.dart';
import 'my_orders_screen.dart';
import 'my_addresses_screen.dart';
import 'help_support_screen.dart';
import 'notifications_screen.dart';
import 'favorites_screen.dart';
import 'payment_methods_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.logout,
                    color: Colors.red,
                    size: 36,
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Logout',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Are you sure you want to logout?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding:
                          const EdgeInsets.symmetric(
                              vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                              color: Colors.black87),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: ElevatedButton(
                        // ✅ UPDATED: clearUserSession() use ho raha hai
                        onPressed: () {
                          clearUserSession();
                          Navigator.pop(context);
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                              const LoginScreen(),
                            ),
                                (route) => false,
                          );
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
                        child: const Text(
                          'Logout',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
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
          'Profile',
          style: TextStyle(
            color: globalDarkMode
                ? Colors.white
                : Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [

            // ── Profile Header ───────────────────────────────
            Container(
              width: double.infinity,
              color: globalDarkMode
                  ? Colors.grey[850]
                  : Colors.white,
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [

                  // Avatar
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.orange,
                        backgroundImage:
                        globalUserImagePath.isNotEmpty
                            ? FileImage(
                            File(globalUserImagePath))
                            : null,
                        child: globalUserImagePath.isEmpty
                            ? Text(
                          globalUserName.isEmpty
                              ? '?'
                              : globalUserName[0]
                              .toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 36,
                          ),
                        )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                const EditProfileScreen(),
                              ),
                            );
                            setState(() {});
                          },
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: const BoxDecoration(
                              color: Colors.orange,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.edit,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Name
                  Text(
                    globalUserName.isEmpty
                        ? 'Your Name'
                        : globalUserName,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: globalDarkMode
                          ? Colors.white
                          : Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 4),

                  // Email
                  if (globalUserEmail.isNotEmpty)
                    Text(
                      globalUserEmail,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),

                  const SizedBox(height: 4),

                  // Phone
                  if (globalUserPhone.isNotEmpty)
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.phone_outlined,
                          color: Colors.grey,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          globalUserPhone,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),

                  const SizedBox(height: 6),

                  // Location
                  if (globalUserLocation.isNotEmpty)
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Colors.orange,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            globalUserLocation,
                            style: TextStyle(
                              color: globalDarkMode
                                  ? Colors.grey[400]
                                  : Colors.grey,
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                  const SizedBox(height: 16),

                  // ✅ Stats — real time counts
                  Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 14),
                    decoration: BoxDecoration(
                      color: globalDarkMode
                          ? Colors.grey[800]
                          : Colors.orange
                          .withValues(alpha: 0.06),
                      borderRadius:
                      BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceEvenly,
                      children: [
                        _statItem(
                          'Orders',
                          '$globalOrdersCount',
                          Icons.receipt_long_outlined,
                        ),
                        Container(
                            width: 1,
                            height: 40,
                            color: Colors.grey[300]),
                        _statItem(
                          'Saved',
                          '${globalFavorites.length}',
                          Icons.favorite_outline,
                        ),
                        Container(
                            width: 1,
                            height: 40,
                            color: Colors.grey[300]),
                        _statItem(
                          'Address',
                          '${globalAddresses.length}',
                          Icons.location_on_outlined,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Edit Profile Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                            const EditProfileScreen(),
                          ),
                        );
                        setState(() {}); // ✅ refresh
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(
                            vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Edit Profile',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── Menu Items ───────────────────────────────────
            Container(
              color: globalDarkMode
                  ? Colors.grey[850]
                  : Colors.white,
              child: Column(
                children: [

                  _menuItem(
                    icon: Icons.shopping_bag_outlined,
                    label: 'My Orders',
                    value: '$globalOrdersCount orders',
                    color: Colors.orange,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                            const MyOrdersScreen()),
                      );
                      setState(() {});
                    },
                  ),

                  _divider(),

                  _menuItem(
                    icon: Icons.location_on_outlined,
                    label: 'My Addresses',
                    value:
                    '${globalAddresses.length} saved',
                    color: Colors.blue,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                            const MyAddressesScreen()),
                      );
                      setState(() {}); // ✅ count update
                    },
                  ),

                  _divider(),

                  _menuItem(
                    icon: Icons.payment_outlined,
                    label: 'Payment Methods',
                    value:
                    '${globalSavedPayments.length} saved',
                    color: Colors.green,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                            const PaymentMethodsScreen()),
                      );
                      setState(() {});
                    },
                  ),

                  _divider(),

                  _menuItem(
                    icon: Icons.favorite_outline,
                    label: 'Favorites',
                    value:
                    '${globalFavorites.length} saved',
                    color: Colors.red,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                            const FavoritesScreen()),
                      );
                      setState(() {});
                    },
                  ),

                  _divider(),

                  // Dark Mode
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.indigo
                                .withValues(alpha: 0.1),
                            borderRadius:
                            BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.dark_mode_outlined,
                            color: Colors.indigo,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Dark Mode',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: globalDarkMode
                                      ? Colors.white
                                      : Colors.black87,
                                  fontWeight:
                                  FontWeight.w500,
                                ),
                              ),
                              Text(
                                globalDarkMode
                                    ? 'On'
                                    : 'Off',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: globalDarkMode,
                          activeTrackColor: Colors.orange,
                          activeThumbColor: Colors.white,
                          onChanged: (val) {
                            setState(() {
                              globalDarkMode = val;
                            });
                          },
                        ),
                      ],
                    ),
                  ),

                  _divider(),

                  _menuItem(
                    icon: Icons.notifications_outlined,
                    label: 'Notifications',
                    value:
                    '${globalNotifications.where((n) => !n['isRead']).length} unread',
                    color: Colors.purple,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                            const NotificationsScreen()),
                      );
                      setState(() {});
                    },
                  ),

                  _divider(),

                  _menuItem(
                    icon: Icons.help_outline,
                    label: 'Help & Support',
                    value: 'Chat with us',
                    color: Colors.teal,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                          const HelpSupportScreen()),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Logout
            Container(
              color: globalDarkMode
                  ? Colors.grey[850]
                  : Colors.white,
              child: GestureDetector(
                onTap: _showLogoutDialog,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 16),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.red
                              .withValues(alpha: 0.1),
                          borderRadius:
                          BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.logout,
                          color: Colors.red,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Text(
                          'Logout',
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.grey[400],
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _statItem(
      String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.orange, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.orange,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      color: globalDarkMode
                          ? Colors.white
                          : Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.grey[400],
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() {
    return Divider(
      height: 1,
      color: Colors.grey[100],
      indent: 72,
    );
  }
}