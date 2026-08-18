import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../../app/theme/app_colors.dart';

/// Interactive search bar for Bill History.
///
/// - Tapping anywhere on the search bar or search icon focuses the field & opens keyboard.
/// - Typing triggers [onSearchChanged].
/// - Tapping the microphone opens a Google-style voice overlay and converts
///   speech to text directly in the search field — no navigation needed.
class HistorySearchBar extends StatefulWidget {
  const HistorySearchBar({
    super.key,
    this.onSearchChanged,
    // onMicPressed kept for backward-compat but no longer used externally
    this.onMicPressed,
  });

  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onMicPressed;

  @override
  State<HistorySearchBar> createState() => _HistorySearchBarState();
}

class _HistorySearchBarState extends State<HistorySearchBar>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  // ── Speech-to-Text ──
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  bool _speechAvailable = false;
  String _liveWords = '';

  // ── Pulse animation for the mic orb ──
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _pulseAnim = Tween<double>(begin: 1.0, end: 1.22).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _initSpeech();
  }

  Future<void> _initSpeech() async {
    _speechAvailable = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (mounted) {
            setState(() => _isListening = false);
            _pulseController.stop();
          }
        }
      },
      onError: (err) {
        if (mounted) {
          setState(() => _isListening = false);
          _pulseController.stop();
        }
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _handleSearchChanged(String value) {
    widget.onSearchChanged?.call(value);
    setState(() {});
  }

  // ── Opens the Google-style voice bottom sheet ──
  void _startVoiceSearch() async {
    if (!_speechAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Microphone not available')),
      );
      return;
    }

    _focusNode.unfocus();
    setState(() {
      _isListening = true;
      _liveWords = '';
    });
    _pulseController.repeat(reverse: true);

    await _speech.listen(
      onResult: (result) {
        if (mounted) {
          setState(() => _liveWords = result.recognizedWords);
          if (result.finalResult) {
            _controller.text = result.recognizedWords;
            _controller.selection = TextSelection.fromPosition(
              TextPosition(offset: _controller.text.length),
            );
            widget.onSearchChanged?.call(result.recognizedWords);
            setState(() => _isListening = false);
            _pulseController.stop();
            if (Navigator.of(context).canPop()) Navigator.of(context).pop();
          }
        }
      },
      listenOptions: stt.SpeechListenOptions(
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 4),
        partialResults: true,
        localeId: 'en_IN',
      ),
    );

    if (!mounted) return;
    
    // Show voice overlay sheet
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      builder: (_) => _VoiceOverlaySheet(
        pulseAnim: _pulseAnim,
        liveWordsGetter: () => _liveWords,
        onStop: () {
          _speech.stop();
          setState(() => _isListening = false);
          _pulseController.stop();
          if (_liveWords.isNotEmpty) {
            _controller.text = _liveWords;
            _controller.selection = TextSelection.fromPosition(
              TextPosition(offset: _controller.text.length),
            );
            widget.onSearchChanged?.call(_liveWords);
          }
          Navigator.of(context).pop();
        },
      ),
    );

    if (_isListening) {
      _speech.stop();
      if (mounted) {
        setState(() => _isListening = false);
        _pulseController.stop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _focusNode.requestFocus(),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.searchBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.divider,
            width: 1,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => _focusNode.requestFocus(),
              child: const Icon(
                Icons.search,
                color: AppColors.textHint,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                onChanged: _handleSearchChanged,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'Search by Invoice #, Customer or Vehicle',
                  border: InputBorder.none,
                  isCollapsed: true,
                ),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (_controller.text.isNotEmpty)
              IconButton(
                onPressed: () {
                  _controller.clear();
                  _handleSearchChanged('');
                },
                splashRadius: 20,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 32,
                  minHeight: 32,
                ),
                icon: const Icon(
                  Icons.clear,
                  color: AppColors.textHint,
                  size: 20,
                ),
              ),
            const SizedBox(width: 4),
            // ── Mic button: red + pulsing when listening ──
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _isListening
                  ? ScaleTransition(
                      key: const ValueKey('listening'),
                      scale: _pulseAnim,
                      child: IconButton(
                        onPressed: () {
                          _speech.stop();
                          setState(() => _isListening = false);
                          _pulseController.stop();
                        },
                        splashRadius: 22,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                        icon: const Icon(
                          Icons.mic,
                          color: Colors.red,
                          size: 24,
                        ),
                      ),
                    )
                  : IconButton(
                      key: const ValueKey('idle'),
                      onPressed: _startVoiceSearch,
                      splashRadius: 22,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                      icon: const Icon(
                        Icons.mic_none,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  Google-style Voice Overlay Sheet
// ═══════════════════════════════════════════════════════════════
class _VoiceOverlaySheet extends StatefulWidget {
  const _VoiceOverlaySheet({
    required this.pulseAnim,
    required this.liveWordsGetter,
    required this.onStop,
  });

  final Animation<double> pulseAnim;
  final String Function() liveWordsGetter;
  final VoidCallback onStop;

  @override
  State<_VoiceOverlaySheet> createState() => _VoiceOverlaySheetState();
}

class _VoiceOverlaySheetState extends State<_VoiceOverlaySheet> {
  late final Stream<String> _wordStream;

  @override
  void initState() {
    super.initState();
    _wordStream = Stream.periodic(
      const Duration(milliseconds: 100),
      (_) => widget.liveWordsGetter(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Drag handle ──
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),

          // ── Live transcription text ──
          StreamBuilder<String>(
            stream: _wordStream,
            builder: (context, snapshot) {
              final words = snapshot.data ?? '';
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: words.isEmpty
                    ? Text(
                        'Listening…',
                        key: const ValueKey('hint'),
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w400,
                        ),
                      )
                    : Text(
                        words,
                        key: ValueKey(words),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          color: Color(0xFF1A1A2E),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              );
            },
          ),
          const SizedBox(height: 32),

          // ── Pulsing green mic orb ──
          ScaleTransition(
            scale: widget.pulseAnim,
            child: GestureDetector(
              onTap: widget.onStop,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4CAF50).withValues(alpha: 0.45),
                      blurRadius: 20,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(Icons.mic, color: Colors.white, size: 32),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── Cancel ──
          TextButton(
            onPressed: widget.onStop,
            child: Text(
              'Cancel',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}