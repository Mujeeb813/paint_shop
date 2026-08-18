import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import '../../../app/theme/app_colors.dart';

class SuccessBottomSheet extends StatelessWidget {
  const SuccessBottomSheet({
    super.key,
    required this.customerPhone,
    required this.screenshotController,
    required this.totalAmount,
  });

  final String? customerPhone;
  final ScreenshotController screenshotController;
  final double totalAmount;

  Future<String?> _captureInvoice(BuildContext context) async {
    try {
      final image = await screenshotController.capture();
      if (image == null) return null;

      if (!kIsWeb) {
        final directory = await getApplicationDocumentsDirectory();
        final imagePath = '${directory.path}/invoice_${DateTime.now().millisecondsSinceEpoch}.png';
        final file = File(imagePath);
        await file.writeAsBytes(image);
        return imagePath;
      } else {
        return 'web_image'; 
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to capture invoice: $e')),
        );
      }
      return null;
    }
  }

  String _formatPhoneForWhatsApp(String? rawPhone) {
    if (rawPhone == null || rawPhone.isEmpty) return '';
    var digits = rawPhone.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('0')) {
      digits = '92${digits.substring(1)}';
    } else if (!digits.startsWith('92') && !digits.startsWith('+') && digits.length == 10) {
      digits = '92$digits';
    }
    return digits;
  }

  void _shareViaWhatsApp(BuildContext context) async {
    final phone = _formatPhoneForWhatsApp(customerPhone);
    final text = Uri.encodeComponent('Hello, here is your bill from PaintShop for Rs ${totalAmount.toStringAsFixed(0)}. Thank you for your business!');
    
    if (phone.isEmpty) {
      final url = Uri.parse("https://wa.me/?text=$text");
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
      return;
    }

    final imagePath = await _captureInvoice(context);

    if (kIsWeb || imagePath == null) {
      final url = Uri.parse("https://wa.me/$phone?text=$text");
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    } else {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(imagePath)],
          text: 'Hello, here is your bill from PaintShop for Rs ${totalAmount.toStringAsFixed(0)}. Thank you!',
        ),
      );
    }
  }

  void _shareViaSMS(BuildContext context) async {
    final phone = customerPhone?.replaceAll(RegExp(r'\D'), '') ?? '';
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No phone number provided for SMS.')),
      );
      return;
    }
    
    final text = 'Hello, your PaintShop bill total is Rs ${totalAmount.toStringAsFixed(0)}. Thank you!';
    final url = Uri.parse("sms:$phone?body=${Uri.encodeComponent(text)}");
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open SMS app.')),
        );
      }
    }
  }

  void _downloadScreenshot(BuildContext context) async {
    final imagePath = await _captureInvoice(context);
    if (imagePath == null) return;

    if (context.mounted) {
      if (kIsWeb) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invoice captured!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invoice saved: $imagePath')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle,
            color: AppColors.primary,
            size: 64,
          ),
          const SizedBox(height: 16),
          const Text(
            'Invoice Saved Successfully!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Share the bill with your customer directly.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textHint,
            ),
          ),
          const SizedBox(height: 28),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ShareOptionButton(
                icon: Icons.chat,
                label: 'WhatsApp',
                color: const Color(0xFF25D366),
                onTap: () => _shareViaWhatsApp(context),
              ),
              _ShareOptionButton(
                icon: Icons.sms,
                label: 'SMS',
                color: Colors.blueAccent,
                onTap: () => _shareViaSMS(context),
              ),
              _ShareOptionButton(
                icon: Icons.download,
                label: 'Download',
                color: Colors.orange,
                onTap: () => _downloadScreenshot(context),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Back to Home',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareOptionButton extends StatelessWidget {
  const _ShareOptionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
