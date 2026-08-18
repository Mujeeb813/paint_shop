import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';

/// Full-width rounded green "Start Recording" button.
///
/// Displays a white waveform icon alongside the button label.
/// Has a large touch target for comfortable tapping.
class RecordingButton extends StatelessWidget {
  const RecordingButton({
    super.key,
    required this.label,
    this.onPressed,
    this.color,
  });

  /// Button label text (e.g. "Start Recording").
  final String label;

  /// Optional press callback (not wired to recording per requirements).
  final VoidCallback? onPressed;

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: onPressed ?? () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? AppColors.primary,
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.graphic_eq_rounded,
              color: AppColors.white,
              size: 24,
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: AppTextStyles.buttonLabel,
            ),
          ],
        ),
      ),
    );
  }
}
