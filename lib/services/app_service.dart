import '../product_model.dart';

// ── Currency Helper ───────────────────────────────────────────
String formatPKR(double amount) {
  if (amount >= 1000) {
    String formatted = amount.toStringAsFixed(0);
    String result = '';
    int count = 0;
    for (int i = formatted.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) result = ',$result';
      result = formatted[i] + result;
      count++;
    }
    return 'Rs. $result';
  }
  return 'Rs. ${amount.toStringAsFixed(0)}';
}

// ── Products ──────────────────────────────────────────────────
List<ProductModel> globalProducts = [];

// ── User Data ─────────────────────────────────────────────────
String globalUserName = '';
String globalUserLocation = '';
String globalUserPhone = '';
String globalUserEmail = '';
String globalUserImagePath = '';
String globalUserPassword = '';

// ── Dark Mode ─────────────────────────────────────────────────
bool globalDarkMode = false;

// ── Orders ────────────────────────────────────────────────────
int globalOrdersCount = 0;
List<Map<String, dynamic>> globalUserOrders = [];
List<Map<String, dynamic>> globalOrders = [];

// ── Addresses ─────────────────────────────────────────────────
List<Map<String, dynamic>> globalAddresses = [];

// ── Favorites ─────────────────────────────────────────────────
List<ProductModel> globalFavorites = [];

// ── Cart ──────────────────────────────────────────────────────
List<Map<String, dynamic>> globalCart = [];

// ── Admin Payment Methods ─────────────────────────────────────
List<Map<String, dynamic>> globalAdminPaymentMethods = [];

// ── Admin Delivery Settings ───────────────────────────────────
bool globalDeliveryEnabled = true;
double globalDeliveryCharge = 150; // PKR
double globalExpressDeliveryCharge = 300; // PKR
double globalFreeDeliveryAbove = 0; // 0 = no free threshold

// ── User Saved Payments ───────────────────────────────────────
Map<String, Map<String, String>> globalSavedPayments = {};

// ── Notifications ─────────────────────────────────────────────
List<Map<String, dynamic>> globalNotifications = [
  {
    'title': 'Welcome to FoodExpress!',
    'body': 'Start exploring food near you.',
    'icon': 'welcome',
    'time': 'Just now',
    'isRead': false,
  },
];

// ── Support Tickets ───────────────────────────────────────────
List<Map<String, dynamic>> globalSupportTickets = [];

// ── Helpers ───────────────────────────────────────────────────
String currentTime() {
  final now = DateTime.now();
  return '${now.day}/${now.month} ${now.hour}:${now.minute.toString().padLeft(2, '0')}';
}

String generateOrderId() {
  return 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
}

String generateTicketId() {
  return 'TKT-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
}

void clearUserSession() {
  globalUserOrders = [];
  globalCart = [];
  globalOrdersCount = 0;
  globalAddresses = [];
  globalFavorites = [];
  globalSavedPayments = {};
  globalUserName = '';
  globalUserLocation = '';
  globalUserPhone = '';
  globalUserEmail = '';
  globalUserImagePath = '';
  globalUserPassword = '';
}