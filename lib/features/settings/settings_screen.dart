import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import 'widgets/settings_section.dart';
import 'widgets/settings_tile.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _workshopName = 'Prime Auto Paint Shop';
  String _phoneNumber = '+92 300 1234567';
  String _address = 'Main Auto Workshop Road';
  String _currency = 'PKR (Rs)';
  String _invoicePrefix = 'INV-';
  String _defaultAdvance = '30%';
  final String _language = 'Roman Urdu / English';
  bool _voiceRecognitionEnabled = true;

  void _editTextField({
    required String title,
    required String initialValue,
    required Function(String) onSave,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final controller = TextEditingController(text: initialValue);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        content: TextField(
          controller: controller,
          keyboardType: keyboardType,
          autofocus: true,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
            ),
            onPressed: () {
              final val = controller.text.trim();
              if (val.isNotEmpty) {
                onSave(val);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _selectCurrency() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Currency',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.currency_rupee, color: AppColors.primary),
                title: const Text('Pakistani Rupee (PKR / Rs)'),
                trailing: _currency.contains('PKR') ? const Icon(Icons.check, color: AppColors.primary) : null,
                onTap: () {
                  setState(() => _currency = 'PKR (Rs)');
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                leading: const Icon(Icons.currency_rupee, color: AppColors.primary),
                title: const Text('Indian Rupee (INR / ₹)'),
                trailing: _currency.contains('INR') ? const Icon(Icons.check, color: AppColors.primary) : null,
                onTap: () {
                  setState(() => _currency = 'INR (₹)');
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                leading: const Icon(Icons.attach_money, color: AppColors.primary),
                title: const Text('US Dollar (USD / \$)'),
                trailing: _currency.contains('USD') ? const Icon(Icons.check, color: AppColors.primary) : null,
                onTap: () {
                  setState(() => _currency = 'USD (\$)');
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.palette_outlined, color: AppColors.primary),
            SizedBox(width: 8),
            Text('PaintShop AI', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'PaintShop is an AI-powered voice billing and customer management application designed specifically for automotive paint and denting workshops.',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            SizedBox(height: 14),
            Text('Version: 1.0.0 (Production Build)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            Text('Engine: Google Gemini 2.0 Flash + Supabase', style: TextStyle(fontSize: 12, color: AppColors.textHint)),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Privacy & Security', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Text(
            'Your billing and customer data is securely stored in your private cloud database. Voice transcripts are processed solely for invoice generation and are not stored permanently for third-party tracking.',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Understood'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 2,
        shadowColor: Colors.black26,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        children: [
          // ── General ──
          SettingsSection(
            title: 'General',
            children: [
              SettingsTile(
                icon: Icons.store_outlined,
                title: 'Workshop Name',
                subtitle: _workshopName,
                onTap: () => _editTextField(
                  title: 'Edit Workshop Name',
                  initialValue: _workshopName,
                  onSave: (v) => setState(() => _workshopName = v),
                ),
              ),
              SettingsTile(
                icon: Icons.phone_outlined,
                title: 'Phone Number',
                subtitle: _phoneNumber,
                onTap: () => _editTextField(
                  title: 'Edit Phone Number',
                  initialValue: _phoneNumber,
                  keyboardType: TextInputType.phone,
                  onSave: (v) => setState(() => _phoneNumber = v),
                ),
              ),
              SettingsTile(
                icon: Icons.location_on_outlined,
                title: 'Workshop Address',
                subtitle: _address,
                showDivider: false,
                onTap: () => _editTextField(
                  title: 'Edit Workshop Address',
                  initialValue: _address,
                  onSave: (v) => setState(() => _address = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ── Billing ──
          SettingsSection(
            title: 'Billing',
            children: [
              SettingsTile(
                icon: Icons.currency_exchange,
                title: 'Currency',
                valueText: _currency,
                onTap: _selectCurrency,
              ),
              SettingsTile(
                icon: Icons.tag,
                title: 'Invoice Prefix',
                valueText: _invoicePrefix,
                onTap: () => _editTextField(
                  title: 'Edit Invoice Prefix',
                  initialValue: _invoicePrefix,
                  onSave: (v) => setState(() => _invoicePrefix = v),
                ),
              ),
              SettingsTile(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Default Advance',
                valueText: _defaultAdvance,
                showDivider: false,
                onTap: () => _editTextField(
                  title: 'Edit Default Advance %',
                  initialValue: _defaultAdvance,
                  keyboardType: TextInputType.number,
                  onSave: (v) => setState(() => _defaultAdvance = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ── Voice Settings ──
          SettingsSection(
            title: 'Voice & AI Settings',
            children: [
              SettingsTile(
                icon: Icons.language,
                title: 'Language',
                valueText: _language,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Auto Roman Urdu, Urdu & English are enabled.')),
                  );
                },
              ),
              SettingsTile(
                icon: Icons.mic,
                title: 'Voice Recognition',
                showDivider: false,
                trailing: Switch(
                  value: _voiceRecognitionEnabled,
                  onChanged: (val) => setState(() => _voiceRecognitionEnabled = val),
                  activeThumbColor: AppColors.primary,
                  activeTrackColor: AppColors.primaryLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ── App ──
          SettingsSection(
            title: 'App & Data',
            children: [
              SettingsTile(
                icon: Icons.cloud_sync_outlined,
                title: 'Sync Supabase Data',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Database is live synced with Supabase.')),
                  );
                },
              ),
              SettingsTile(
                icon: Icons.info_outline,
                title: 'About App',
                onTap: _showAboutDialog,
              ),
              SettingsTile(
                icon: Icons.shield_outlined,
                title: 'Privacy Policy',
                showDivider: false,
                onTap: _showPrivacyPolicy,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // ── Version ──
          const Center(
            child: Text(
              'Version 1.0.0 • PaintShop AI',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textHint,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
