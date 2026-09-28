import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/fan_club_model.dart';

class StickyVoteBar extends StatelessWidget {
  final CycleNomineeModel? selectedNominee;
  final bool isLoading;
  final bool isPro;
  final VoidCallback onConfirm;
  final ValueChanged<String>? onQuoteChanged;

  const StickyVoteBar({
    super.key,
    required this.selectedNominee,
    required this.isLoading,
    required this.isPro,
    required this.onConfirm,
    this.onQuoteChanged,
  });

  @override
  Widget build(BuildContext context) {
    final hasSelection = selectedNominee != null;

    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        border: const Border(
          top: BorderSide(color: AppColors.darkBorder, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasSelection) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.verified, color: Color(0xFFE4E4E7), size: 14),
                    const SizedBox(width: 6),
                    Text(
                      'SELECTED NOMINEE: ${selectedNominee!.playerName} (${selectedNominee!.position})',
                      style: const TextStyle(
                        color: Color(0xFFA1A1AA),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                if (isPro)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD700).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: const Color(0xFFFFD700), width: 0.5),
                    ),
                    child: const Text(
                      '👑 VIP BALLOT',
                      style: TextStyle(
                        color: Color(0xFFFFD700),
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
          ],

          // Big Electric Lime Action Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: hasSelection && !isLoading ? onConfirm : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: hasSelection ? Colors.white : const Color(0xFF27272A),
                foregroundColor: Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.black,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.lock_outline,
                          size: 18,
                          color: hasSelection ? Colors.black : const Color(0xFF71717A),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          hasSelection ? 'LOCK IN MY VOTE (CONFIRM)' : 'SELECT A NOMINEE TO VOTE',
                          style: TextStyle(
                            color: hasSelection ? Colors.black : const Color(0xFF71717A),
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
