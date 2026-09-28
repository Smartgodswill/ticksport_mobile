import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/fan_club_model.dart';

class NomineeVotingCard extends StatefulWidget {
  final CycleNomineeModel nominee;
  final bool isSelected;
  final bool isPro;
  final VoidCallback onSelect;
  final VoidCallback onUpgradePro;

  const NomineeVotingCard({
    super.key,
    required this.nominee,
    required this.isSelected,
    required this.isPro,
    required this.onSelect,
    required this.onUpgradePro,
  });

  @override
  State<NomineeVotingCard> createState() => _NomineeVotingCardState();
}

class _NomineeVotingCardState extends State<NomineeVotingCard> {
  bool _expandedDossier = false;

  @override
  Widget build(BuildContext context) {
    final nom = widget.nominee;
    final isSel = widget.isSelected;
    final stats = nom.coreStats;
    final adv = nom.advancedStats;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isSel ? const Color(0xFF18181B) : AppColors.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSel ? const Color(0xFFE4E4E7) : AppColors.darkBorder,
          width: isSel ? 1.5 : 1,
        ),
        boxShadow: isSel
            ? [
                BoxShadow(
                  color: const Color(0xFFE4E4E7).withValues(alpha: 0.12),
                  blurRadius: 14,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: widget.onSelect,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Top Header Row: Photo + Name/Position + Selection Radio ────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Player Avatar / Photo
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1F1F23),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSel ? const Color(0xFFE4E4E7) : Colors.white12,
                          width: 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: nom.playerPhoto != null && nom.playerPhoto!.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: nom.playerPhoto!,
                                fit: BoxFit.cover,
                                placeholder: (context, index) => const Center(
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                errorWidget: (context, url, error) => const Icon(
                                  Icons.person,
                                  color: Colors.white54,
                                  size: 28,
                                ),
                              )
                            : const Icon(
                                Icons.person,
                                color: Colors.white54,
                                size: 28,
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Name + Position
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  nom.playerName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF27272A),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  nom.position,
                                  style: const TextStyle(
                                    color: Color(0xFFA1A1AA),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),

                          // Core Stats Badges Row
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              if (stats.goals > 0)
                                _statPill('${stats.goals} ${stats.goals == 1 ? "Goal" : "Goals"}', const Color(0xFFE4E4E7)),
                              if (stats.assists > 0)
                                _statPill('${stats.assists} ${stats.assists == 1 ? "Assist" : "Assists"}', const Color(0xFFE4E4E7)),
                              if (stats.rating > 0)
                                _statPill('${stats.rating.toStringAsFixed(1)} Rating', const Color(0xFFE4E4E7), isDarkText: true),
                              if (stats.minutes > 0)
                                _statPill('${stats.minutes}m', const Color(0xFFA1A1AA)),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Radio Check Indicator
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSel ? const Color(0xFFE4E4E7) : Colors.transparent,
                        border: Border.all(
                          color: isSel ? const Color(0xFFE4E4E7) : const Color(0xFF52525B),
                          width: 1.5,
                        ),
                      ),
                      child: isSel
                          ? const Icon(
                              Icons.check,
                              size: 18,
                              color: Colors.black,
                            )
                          : null,
                    ),
                  ],
                ),

                // ── Live Exit Poll Bar (Available for PRO or Public Summary) ────
                if (nom.liveExitPoll != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.flash_on, color: Color(0xFFE4E4E7), size: 13),
                          const SizedBox(width: 4),
                          const Text(
                            'LIVE EXIT POLL',
                            style: TextStyle(
                              color: Color(0xFFA1A1AA),
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${nom.liveExitPoll!.percentage.toStringAsFixed(1)}% (${nom.liveExitPoll!.voteCount} votes)',
                        style: const TextStyle(
                          color: Color(0xFFE4E4E7),
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (nom.liveExitPoll!.percentage / 100.0).clamp(0.0, 1.0),
                      backgroundColor: const Color(0xFF27272A),
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFE4E4E7)),
                      minHeight: 4,
                    ),
                  ),
                ],

                // ── PRO AI Tactical Dossier Accordion ─────────────────────────
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _expandedDossier = !_expandedDossier;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: widget.isPro ? const Color(0xFF1E1C12) : const Color(0xFF1A1A1E),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: widget.isPro ? const Color(0xFFFFD700).withValues(alpha: 0.4) : const Color(0xFF3F3F46),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              widget.isPro ? Icons.auto_awesome : Icons.lock_outline,
                              size: 14,
                              color: widget.isPro ? const Color(0xFFFFD700) : const Color(0xFFA1A1AA),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              widget.isPro ? 'AI TACTICAL DOSSIER' : 'PRO TACTICAL DOSSIER',
                              style: TextStyle(
                                color: widget.isPro ? const Color(0xFFFFD700) : const Color(0xFFA1A1AA),
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        Icon(
                          _expandedDossier ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                          size: 18,
                          color: const Color(0xFFA1A1AA),
                        ),
                      ],
                    ),
                  ),
                ),

                if (_expandedDossier) ...[
                  const SizedBox(height: 8),
                  if (widget.isPro) ...[
                    // PRO View: Unlocked deep metrics & Gemini AI dossier
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF141417),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFFD700).withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (adv != null) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _advStatCol('DUELS WON', '${adv.duelsWon}%'),
                                _advStatCol('KEY PASSES', '${adv.keyPasses}'),
                                _advStatCol('RECOVERIES', '${adv.recoveries}'),
                                _advStatCol('TOP SPEED', adv.sprintSpeed),
                              ],
                            ),
                            const SizedBox(height: 10),
                            const Divider(color: Color(0xFF27272A), height: 1),
                            const SizedBox(height: 8),
                          ],
                          Row(
                            children: const [
                              Icon(Icons.psychology, color: Color(0xFFFFD700), size: 14),
                              SizedBox(width: 4),
                              Text(
                                'GEMINI AI SCOUTING DOSSIER',
                                style: TextStyle(
                                  color: Color(0xFFFFD700),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            nom.aiDossier ??
                                'Exceptional tactical contribution with dominant offensive transitions and pressing efficiency.',
                            style: const TextStyle(
                              color: Color(0xFFE4E4E7),
                              fontSize: 12,
                              height: 1.4,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    // Free View: Teaser with Upgrade CTA
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF141417),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF27272A)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Unlock duels won, key passes, sprint telemetry, and AI-generated tactical dossiers.',
                            style: TextStyle(
                              color: Color(0xFFA1A1AA),
                              fontSize: 11.5,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: widget.onUpgradePro,
                            child: Row(
                              children: const [
                                Icon(Icons.star, color: Color(0xFFFFD700), size: 14),
                                SizedBox(width: 4),
                                Text(
                                  'Upgrade to PRO for Full Depth →',
                                  style: TextStyle(
                                    color: Color(0xFFFFD700),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statPill(String label, Color color, {bool isDarkText = false}) {
    final bg = isDarkText ? const Color(0xFFE4E4E7) : const Color(0xFF1F1F23);
    final border = isDarkText ? const Color(0xFFFFFFFF) : const Color(0xFF3F3F46);
    final text = isDarkText ? Colors.black : color;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: border,
          width: 0.8,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: text,
          fontSize: 11,
          fontWeight: isDarkText ? FontWeight.w900 : FontWeight.w700,
        ),
      ),
    );
  }

  Widget _advStatCol(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF71717A),
            fontSize: 9,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
