import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import 'widgets/microphone_button.dart';
import 'widgets/voice_waveform.dart';
import 'widgets/transcript_card.dart';
import 'widgets/recording_button.dart';
import '../creating_bill/creating_bill_screen.dart';

class VoiceBillScreen extends StatefulWidget {
  const VoiceBillScreen({
    super.key,
    this.customerName,
    this.phone,
    this.vehicleName,
  });

  final String? customerName;
  final String? phone;
  final String? vehicleName;

  @override
  State<VoiceBillScreen> createState() => _VoiceBillScreenState();
}

class _VoiceBillScreenState extends State<VoiceBillScreen> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  bool _speechAvailable = false;
  String _text = 'Press the mic to start speaking...';

  final List<String> _quickPresets = [
    "Full body paint 15000, dent removal 3000, 5000 advance mila",
    "Front bumper paint 3500 aur rubbing polish 2000",
    "Bonnet paint aur denting 8000, paid in full",
  ];

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }

  Future<bool> _checkAndRequestPermission() async {
    if (kIsWeb) return true;

    var status = await Permission.microphone.status;
    if (status.isGranted) return true;

    status = await Permission.microphone.request();
    if (status.isGranted) return true;

    if (status.isPermanentlyDenied) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Microphone Permission Required'),
            content: const Text(
              'Microphone access is permanently denied. Please enable it in Settings or type your bill details manually.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  openAppSettings();
                },
                child: const Text('Open Settings'),
              ),
            ],
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Microphone permission is required to record voice.')),
        );
      }
    }
    return false;
  }

  void _listen() async {
    if (!_isListening) {
      final hasPermission = await _checkAndRequestPermission();
      if (!hasPermission) return;

      _speechAvailable = await _speech.initialize(
        onStatus: (status) {
          debugPrint('Speech status: $status');
          if (status == 'notListening' || status == 'done') {
            if (mounted) {
              setState(() => _isListening = false);
            }
          }
        },
        onError: (errorNotification) {
          debugPrint('Speech error: $errorNotification');
          if (mounted) {
            setState(() => _isListening = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Speech recognition: ${errorNotification.errorMsg}')),
            );
          }
        },
      );

      if (_speechAvailable) {
        setState(() {
          _isListening = true;
          _text = '';
        });
        _speech.listen(
          onResult: (val) {
            if (mounted) {
              setState(() {
                _text = val.recognizedWords;
              });
            }
          },
          listenOptions: stt.SpeechListenOptions(
            listenFor: const Duration(seconds: 30),
            pauseFor: const Duration(seconds: 4),
            localeId: 'ur_PK',
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Speech recognition not available on this device.')),
        );
      }
    } else {
      setState(() => _isListening = false);
      await _speech.stop();
      if (_hasValidTranscript()) {
        _navigateToCreatingBill();
      }
    }
  }

  bool _hasValidTranscript() {
    return _text.trim().isNotEmpty &&
        _text != 'Press the mic to start speaking...';
  }

  void _showManualInputDialog() {
    final textController = TextEditingController(
      text: _hasValidTranscript() ? _text : '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.edit_note, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Type Bill Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Describe the car work, prices, and advance in Urdu or English:',
              style: TextStyle(fontSize: 13, color: AppColors.textHint),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: textController,
              maxLines: 4,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'e.g. Mehran full paint 18000, bumper repair 2500, 5000 advance mila',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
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
              final typed = textController.text.trim();
              if (typed.isNotEmpty) {
                setState(() {
                  _text = typed;
                });
                Navigator.pop(ctx);
                _navigateToCreatingBill();
              } else {
                Navigator.pop(ctx);
              }
            },
            child: const Text('Process with AI'),
          ),
        ],
      ),
    );
  }

  void _navigateToCreatingBill() {
    String finalTranscript = _text.trim();
    if (finalTranscript.isEmpty || finalTranscript == 'Press the mic to start speaking...') {
      finalTranscript = _quickPresets.first;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreatingBillScreen(
          customerName: widget.customerName,
          phone: widget.phone,
          vehicleName: widget.vehicleName,
          voiceTranscript: finalTranscript,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasValidText = _hasValidTranscript();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: AppColors.primary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'New Voice Bill',
          style: AppTextStyles.appBarTitle,
        ),
        centerTitle: false,
        actions: [
          TextButton.icon(
            onPressed: _showManualInputDialog,
            icon: const Icon(Icons.keyboard, size: 18, color: AppColors.primary),
            label: const Text(
              'Type',
              style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: AppColors.divider,
            height: 1,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 16),

              // ── Quick Presets (Horizontal Chips) ──
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Quick Examples:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textHint,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _quickPresets.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    return ActionChip(
                      label: Text(
                        _quickPresets[index],
                        style: const TextStyle(fontSize: 11),
                      ),
                      backgroundColor: AppColors.cardBackground,
                      side: BorderSide(color: AppColors.primary.withValues(alpha: 0.2)),
                      onPressed: () {
                        setState(() {
                          _text = _quickPresets[index];
                        });
                        _navigateToCreatingBill();
                      },
                    );
                  },
                ),
              ),

              const Spacer(flex: 2),

              // ── Central Microphone Button ──
              GestureDetector(
                onTap: _listen,
                child: MicrophoneButton(
                  isRecording: _isListening,
                ),
              ),

              const SizedBox(height: 16),
              Text(
                _isListening ? 'Listening... Speak now' : 'Tap mic to speak or use Type button',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: _isListening ? Colors.redAccent : AppColors.textHint,
                ),
              ),

              const Spacer(flex: 2),

              if (_isListening) const VoiceWaveform() else const SizedBox(height: 50),

              const Spacer(flex: 2),

              // ── Transcript Card ──
              TranscriptCard(
                transcriptText: _text,
                onTapEdit: _showManualInputDialog,
              ),

              const Spacer(flex: 2),

              // ── Bottom Action Buttons ──
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: RecordingButton(
                        label: _isListening ? 'Stop Recording' : 'Start Recording',
                        onPressed: _listen,
                        color: _isListening ? Colors.redAccent : AppColors.primary,
                      ),
                    ),
                    if (!_isListening && hasValidText) ...[
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _navigateToCreatingBill,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Row(
                          children: [
                            Text('Generate', style: TextStyle(fontWeight: FontWeight.bold)),
                            SizedBox(width: 6),
                            Icon(Icons.arrow_forward, size: 18),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
