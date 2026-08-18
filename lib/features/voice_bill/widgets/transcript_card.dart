import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';

/// A card displaying the voice-to-text transcript preview with an optional tap/edit callback.
class TranscriptCard extends StatelessWidget {
  const TranscriptCard({
    super.key,
    required this.transcriptText,
    this.onTapEdit,
  });

  final String transcriptText;
  final VoidCallback? onTapEdit;

  @override
  Widget build(BuildContext context) {
    final isPlaceholder = transcriptText == 'Press the mic to start speaking...' ||
        transcriptText.trim().isEmpty;

    return InkWell(
      onTap: onTapEdit,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isPlaceholder
                ? AppColors.cardShadow
                : AppColors.primary.withValues(alpha: 0.3),
          ),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isPlaceholder
                    ? AppColors.primarySurface
                    : AppColors.primary.withValues(alpha: 0.15),
              ),
              child: Icon(
                Icons.mic_none_rounded,
                color: isPlaceholder ? AppColors.textHint : AppColors.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transcriptText.isEmpty ? 'Tap to type or speak...' : transcriptText,
                    style: isPlaceholder
                        ? AppTextStyles.transcriptBody.copyWith(color: AppColors.textHint)
                        : AppTextStyles.transcriptBody.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (!isPlaceholder && onTapEdit != null)
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text(
                        'Tap to edit text',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (onTapEdit != null)
              IconButton(
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: AppColors.primary,
                ),
                onPressed: onTapEdit,
              ),
          ],
        ),
      ),
    );
  }
}
