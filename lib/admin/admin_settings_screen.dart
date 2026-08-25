import 'package:flutter/material.dart';
import '../services/app_service.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() =>
      _AdminSettingsScreenState();
}

class _AdminSettingsScreenState
    extends State<AdminSettingsScreen> {

  late TextEditingController _deliveryChargeCtrl;
  late TextEditingController _expressChargeCtrl;
  late TextEditingController _freeAboveCtrl;

  @override
  void initState() {
    super.initState();
    _deliveryChargeCtrl = TextEditingController(
        text: globalDeliveryCharge.toStringAsFixed(0));
    _expressChargeCtrl = TextEditingController(
        text: globalExpressDeliveryCharge.toStringAsFixed(0));
    _freeAboveCtrl = TextEditingController(
        text: globalFreeDeliveryAbove.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _deliveryChargeCtrl.dispose();
    _expressChargeCtrl.dispose();
    _freeAboveCtrl.dispose();
    super.dispose();
  }

  void _saveSettings() {
    double? charge =
    double.tryParse(_deliveryChargeCtrl.text.trim());
    double? express =
    double.tryParse(_expressChargeCtrl.text.trim());
    double? freeAbove =
    double.tryParse(_freeAboveCtrl.text.trim());

    if (charge == null || express == null || freeAbove == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid amounts'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      globalDeliveryCharge = charge;
      globalExpressDeliveryCharge = express;
      globalFreeDeliveryAbove = freeAbove;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings saved successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back,
              color: Color(0xFF1A1A2E)),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Color(0xFF1A1A2E),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saveSettings,
            child: const Text(
              'Save',
              style: TextStyle(
                color: Colors.orange,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // ── Delivery Toggle ────────────────────────
            _sectionCard(
              title: 'Delivery Service',
              icon: Icons.delivery_dining_rounded,
              iconColor: Colors.orange,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Enable Delivery',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[800],
                              ),
                            ),
                            Text(
                              globalDeliveryEnabled
                                  ? 'Delivery is currently available'
                                  : 'Delivery is currently disabled',
                              style: TextStyle(
                                fontSize: 12,
                                color: globalDeliveryEnabled
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: globalDeliveryEnabled,
                        activeTrackColor: Colors.orange,
                        activeThumbColor: Colors.white,
                        onChanged: (val) {
                          setState(
                                  () => globalDeliveryEnabled = val);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── Delivery Charges ───────────────────────
            _sectionCard(
              title: 'Delivery Charges',
              icon: Icons.attach_money_rounded,
              iconColor: Colors.green,
              child: Column(
                children: [
                  _chargeField(
                    controller: _deliveryChargeCtrl,
                    label: 'Standard Delivery (PKR)',
                    hint: 'e.g. 150',
                    icon: Icons.delivery_dining_rounded,
                    description:
                    'Charge for standard 30–45 min delivery',
                  ),
                  const SizedBox(height: 12),
                  _chargeField(
                    controller: _expressChargeCtrl,
                    label: 'Express Delivery (PKR)',
                    hint: 'e.g. 300',
                    icon: Icons.flash_on_rounded,
                    description:
                    'Charge for express 10–15 min delivery',
                  ),
                  const SizedBox(height: 16),

                  const Divider(),

                  const SizedBox(height: 12),

                  // Free delivery threshold
                  Row(
                    children: [
                      Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          color: Colors.teal[50],
                          borderRadius:
                          BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.card_giftcard,
                            color: Colors.teal, size: 18),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Free Delivery Threshold',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: Color(0xFF1A1A2E),
                              ),
                            ),
                            Text(
                              'Orders above this amount get free delivery',
                              style: TextStyle(
                                color: Color(0xFF9CA3AF),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _freeAboveCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Minimum Order for Free Delivery (PKR)',
                      hintText: '0 = disabled',
                      prefixIcon: const Icon(
                          Icons.local_offer_outlined,
                          color: Colors.teal),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      helperText:
                      'Set to 0 to disable free delivery offer',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── Preview ────────────────────────────────
            _sectionCard(
              title: 'Delivery Preview',
              icon: Icons.preview_rounded,
              iconColor: Colors.purple,
              child: Column(
                children: [
                  _previewRow(
                    'Standard Delivery',
                    globalDeliveryEnabled
                        ? formatPKR(globalDeliveryCharge)
                        : 'Disabled',
                    globalDeliveryEnabled
                        ? Colors.orange
                        : Colors.red,
                  ),
                  const SizedBox(height: 8),
                  _previewRow(
                    'Express Delivery',
                    globalDeliveryEnabled
                        ? formatPKR(
                        globalExpressDeliveryCharge)
                        : 'Disabled',
                    globalDeliveryEnabled
                        ? Colors.blue
                        : Colors.red,
                  ),
                  const SizedBox(height: 8),
                  _previewRow(
                    'Free Delivery Above',
                    globalFreeDeliveryAbove > 0
                        ? formatPKR(globalFreeDeliveryAbove)
                        : 'Not offered',
                    globalFreeDeliveryAbove > 0
                        ? Colors.green
                        : Colors.grey,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveSettings,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding:
                  const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Save Settings',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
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

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required Widget child,
  }) {
    return Container(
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
              Icon(icon, color: iconColor, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Color(0xFF1A1A2E),
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _chargeField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String description,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: Icon(icon, color: Colors.orange),
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 4, top: 4),
          child: Text(
            description,
            style: TextStyle(
                color: Colors.grey[500], fontSize: 11),
          ),
        ),
      ],
    );
  }

  Widget _previewRow(
      String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                color: Colors.grey[600], fontSize: 13)),
        Text(value,
            style: TextStyle(
                color: valueColor,
                fontWeight: FontWeight.bold,
                fontSize: 13)),
      ],
    );
  }
}