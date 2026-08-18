import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/services/gemini_service.dart';
import '../../models/service.dart';
import 'widgets/paint_bill_logo.dart';
import 'widgets/circular_progress_indicator_widget.dart';
import 'widgets/feature_row.dart';
import '../bill_preview/bill_preview_screen.dart';

class CreatingBillScreen extends StatefulWidget {
  const CreatingBillScreen({
    super.key,
    this.customerName,
    this.phone,
    this.vehicleName,
    this.voiceTranscript = '',
  });

  final String? customerName;
  final String? phone;
  final String? vehicleName;
  final String voiceTranscript;

  @override
  State<CreatingBillScreen> createState() => _CreatingBillScreenState();
}

class _CreatingBillScreenState extends State<CreatingBillScreen> {
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _processWithAI();
  }

  Future<void> _processWithAI() async {
    setState(() {
      _hasError = false;
    });

    try {
      final textToProcess = widget.voiceTranscript.trim().isEmpty 
          ? "Paint work and service required" 
          : widget.voiceTranscript;

      final result = await GeminiService.processVoiceText(textToProcess);
      
      final servicesList = result['services'] as List<dynamic>? ?? [];
      final List<Service> parsedServices = servicesList.map((s) {
        return Service(
          id: '',
          createdAt: DateTime.now(),
          billId: '',
          description: s['description'] ?? 'Paint Work',
          price: (s['price'] as num?)?.toDouble() ?? 0.0,
        );
      }).toList();

      final totalAmount = (result['totalAmount'] as num?)?.toDouble() ?? 0.0;
      final advanceAmount = (result['advanceAmount'] as num?)?.toDouble() ?? 0.0;

      final customerName = (widget.customerName != null && widget.customerName!.isNotEmpty)
          ? widget.customerName
          : result['customerName'] as String?;
      final phone = (widget.phone != null && widget.phone!.isNotEmpty)
          ? widget.phone
          : result['phone'] as String?;
      final vehicleName = (widget.vehicleName != null && widget.vehicleName!.isNotEmpty)
          ? widget.vehicleName
          : result['vehicleName'] as String?;

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => BillPreviewScreen(
              customerName: customerName,
              phone: phone,
              vehicleName: vehicleName,
              services: parsedServices,
              totalAmount: totalAmount,
              advanceAmount: advanceAmount,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
        });
      }
    }
  }

  void _continueManually() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BillPreviewScreen(
          customerName: widget.customerName,
          phone: widget.phone,
          vehicleName: widget.vehicleName,
          services: const [],
          totalAmount: 0.0,
          advanceAmount: 0.0,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const Spacer(flex: 2),
              const PaintBillLogo(),
              const Spacer(flex: 3),
              if (!_hasError) ...[
                const CircularProgressIndicatorWidget(),
                const Spacer(flex: 3),
                const Text(
                  'Creating Bill...',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Please wait while AI prepares the invoice.',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textHint,
                  ),
                  textAlign: TextAlign.center,
                ),
              ] else ...[
                const Icon(
                  Icons.error_outline_rounded,
                  color: Colors.orangeAccent,
                  size: 64,
                ),
                const SizedBox(height: 16),
                const Text(
                  'AI Could Not Parse Voice',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'No worries! You can retry or enter bill details manually.',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textHint,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _processWithAI,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: _continueManually,
                      icon: const Icon(Icons.edit_note),
                      label: const Text('Enter Manually'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ],
              const Spacer(flex: 3),
              const Padding(
                padding: EdgeInsets.fromLTRB(4, 0, 4, 16),
                child: FeatureRow(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
