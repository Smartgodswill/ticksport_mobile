import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/providers/user_status_provider.dart';
import '../../../matches/presentation/providers/matches_provider.dart';
import '../../../matches/domain/entities/match_entity.dart';
import '../../../matches/presentation/widgets/team_logo.dart';
import '../providers/ai_predictions_provider.dart';

class AiChatPage extends ConsumerStatefulWidget {
  const AiChatPage({super.key});

  @override
  ConsumerState<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends ConsumerState<AiChatPage> {
  bool _isAiTyping = false;
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    // Capture notifiers before widget is disposed to prevent Riverpod StateError
    final selectedMatchNotifier = ref.read(chatSelectedMatchProvider.notifier);
    final messagesNotifier = ref.read(chatMessagesProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      selectedMatchNotifier.state = null;
      messagesNotifier.state = [];
    });
    super.dispose();
  }

  void _showPredictionResult(BuildContext context, String matchTitle, String content) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkSurface
              : AppColors.lightSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkBorder
                : AppColors.lightBorder,
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    matchTitle,
                    style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(height: 24),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  content,
                  style: AppTextStyles.bodyMedium.copyWith(height: 1.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }



  @override
  Widget build(BuildContext context) {
    final statusAsync = ref.watch(userStatusProvider);
    final aiPredictionsAsync = ref.watch(aiPredictionsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final liveMatchesAsync = ref.watch(liveMatchesProvider);
    final fixturesAsync = ref.watch(fixturesProvider(today));

    // Combine matches for the drop-down selector
    final List<MatchEntity> matchesList = [];
    if (liveMatchesAsync.hasValue) matchesList.addAll(liveMatchesAsync.value!);
    if (fixturesAsync.hasValue) {
      for (final m in fixturesAsync.value!) {
        if (!matchesList.any((element) => element.id == m.id)) {
          matchesList.add(m);
        }
      }
    }

    final selectedMatch = ref.watch(chatSelectedMatchProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(selectedMatch != null
            ? '${selectedMatch.homeTeamName} vs ${selectedMatch.awayTeamName}'
            : 'AI Insights'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            FocusScope.of(context).unfocus();
            Navigator.of(context).pop();
          },
        ),
      ),
      body: selectedMatch != null
          ? SafeArea(
              child: statusAsync.when(
                loading: () => const Center(child: CircularProgressIndicator(color: AppColors.brandGreen)),
                error: (e, s) => Center(child: Text('Failed to load user status: $e')),
                data: (status) => _buildChatLayout(
                  context,
                  selectedMatch,
                  status,
                  isDark,
                  textPrimary,
                  textSecondary,
                  surfaceColor,
                  borderColor,
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(aiPredictionsProvider);
                ref.read(userStatusProvider.notifier).refresh();
              },
              child: statusAsync.when(
                loading: () => const Center(child: CircularProgressIndicator(color: AppColors.brandGreen)),
                error: (e, s) => Center(child: Text('Failed to load user status: $e')),
                data: (status) {
                  final isFree = status.plan == 'FREE';
                  final promptsText = isFree
                      ? '${status.aiPromptsRemaining ?? 5} lifetime prompts remaining'
                      : 'Unlimited AI Predictions';

                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // ── AI Prediction Header Card ──────────────────────────────────
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0F3322), Color(0xFF001F10)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: AppRadius.lgAll,
                          border: Border.all(color: AppColors.brandGreen.withValues(alpha: 0.35)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  'assets/images/png/applogo.png',
                                  width: 24,
                                  height: 24,
                                  color: AppColors.brandGreen,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Gemini AI Insights',
                                  style: AppTextStyles.titleLarge.copyWith(color: AppColors.darkTextPrimary, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Unlock custom, data-backed match predictions driven by Gemini AI. Get tactical breakdowns, odds analysis, and confidence ratings.',
                              style: AppTextStyles.bodySmall.copyWith(color: AppColors.darkTextSecondary, height: 1.4),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.brandGreen.withValues(alpha: 0.15),
                                    borderRadius: AppRadius.pillAll,
                                    border: Border.all(color: AppColors.brandGreen.withValues(alpha: 0.3)),
                                  ),
                                  child: Text(
                                    promptsText,
                                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.brandGreen, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.brandGreenSurface,
                                    borderRadius: AppRadius.pillAll,
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.toll_rounded, color: AppColors.brandGreen, size: 14),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${status.coinBalance} Coins',
                                        style: AppTextStyles.labelSmall.copyWith(color: AppColors.brandGreen, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                             const SizedBox(height: 16),                       ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      // ── AI Prediction History ──────────────────────────────────────
                      Text('AI Insights History', style: AppTextStyles.titleLarge.copyWith(color: textPrimary)),
                      const SizedBox(height: 12),
                      aiPredictionsAsync.when(
                        loading: () => const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: AppColors.brandGreen))),
                        error: (e, s) => Center(child: Text('Failed to load history: $e', style: AppTextStyles.bodyMedium.copyWith(color: textSecondary))),
                        data: (history) {
                          if (history.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 32),
                                child: Text(
                                  'No AI predictions generated yet.',
                                  style: AppTextStyles.bodySmall.copyWith(color: textSecondary),
                                ),
                              ),
                            );
                          }

                          return ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: history.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 10),
                            itemBuilder: (context, i) {
                              final item = history[i];
                              final dateStr = DateFormat('MMM d, y • HH:mm').format(item.createdAt.toLocal());
                              return Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: surfaceColor,
                                  borderRadius: AppRadius.lgAll,
                                  border: Border.all(color: borderColor),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            item.match,
                                            style: AppTextStyles.titleMedium.copyWith(color: textPrimary, fontWeight: FontWeight.bold),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Image.asset(
                                          'assets/images/png/applogo.png',
                                          width: 16,
                                          height: 16,
                                          color: AppColors.brandGreen,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(dateStr, style: AppTextStyles.bodySmall.copyWith(color: textSecondary, fontSize: 11)),
                                    const SizedBox(height: 12),
                                    OutlinedButton(
                                      onPressed: () => _showPredictionResult(context, item.match, item.prediction),
                                      child: const Text('Read Analysis'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
    );
  }

  Widget _buildChatLayout(
    BuildContext context, 
    MatchEntity match, 
    UserStatus status,
    bool isDark,
    Color textPrimary,
    Color textSecondary,
    Color surfaceColor,
    Color borderColor,
  ) {
    final messages = ref.watch(chatMessagesProvider);
    
    // Auto-initialize messages with welcome text if empty
    if (messages.isEmpty) {
      Future.microtask(() {
        ref.read(chatMessagesProvider.notifier).state = [
          ChatMessage(
            text: 'Hello! I am your Gemini AI assistant. Ask me anything about this match. I can analyze tactics, key players, head-to-head records, or give you a win probability prediction! 🤖⚽',
            isUser: false,
            time: DateTime.now(),
          ),
        ];
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Selected Match Header ──────────────────────────────────────────
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0F2618).withValues(alpha: 0.8) : const Color(0xFFEAF5EF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.brandGreen.withValues(alpha: 0.25),
              width: 1.2,
            ),
          ),
          child: Stack(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TeamLogo(url: match.homeTeamLogo, size: 36),
                        const SizedBox(height: 6),
                        Text(
                          match.homeTeamName,
                          style: AppTextStyles.titleSmall.copyWith(
                            color: textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Home',
                          style: AppTextStyles.bodySmall.copyWith(color: textSecondary, fontSize: 9),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 70,
                    child: Center(
                      child: Text(
                        match.status == MatchStatus.live || match.status == MatchStatus.finished
                            ? '${match.homeScore ?? 0}  -  ${match.awayScore ?? 0}'
                            : 'VS',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TeamLogo(url: match.awayTeamLogo, size: 36),
                        const SizedBox(height: 6),
                        Text(
                          match.awayTeamName,
                          style: AppTextStyles.titleSmall.copyWith(
                            color: textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Away',
                          style: AppTextStyles.bodySmall.copyWith(color: textSecondary, fontSize: 9),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Positioned(
                top: -8,
                right: -8,
                child: GestureDetector(
                  onTap: () {
                    FocusScope.of(context).unfocus();
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // ── Messages Area ──────────────────────────────────────────────────
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: messages.length + (_isAiTyping ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == messages.length) {
                return _buildTypingIndicator(isDark);
              }
              final message = messages[index];
              return _buildChatBubble(message, isDark);
            },
          ),
        ),

        // ── Chat Input ─────────────────────────────────────────────────────
        _buildChatInput(context, match, status, isDark),
      ],
    );
  }

  Widget _buildChatBubble(ChatMessage message, bool isDark) {
    final bg = message.isUser
        ? AppColors.brandGreen
        : (isDark ? const Color(0xFF1E222B) : const Color(0xFFEAEFF5));
    final fg = message.isUser
        ? Colors.black
        : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary);

    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(message.isUser ? 16 : 4),
            bottomRight: Radius.circular(message.isUser ? 4 : 16),
          ),
        ),
        child: Text(
          message.text,
          style: AppTextStyles.bodyMedium.copyWith(color: fg, height: 1.4),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator(bool isDark) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E222B) : const Color(0xFFEAEFF5),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(16),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.smart_toy_rounded,
              size: 16,
              color: AppColors.brandGreen,
            ),
            const SizedBox(width: 8),
            Text(
              'Gemini is thinking...',
              style: AppTextStyles.bodySmall.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatInput(BuildContext context, MatchEntity match, UserStatus status, bool isDark) {
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Container(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 8 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F1115) : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1B1E24) : const Color(0xFFF0F2F5),
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _messageController,
                style: TextStyle(color: textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Ask about this match...',
                  hintStyle: TextStyle(color: textSecondary, fontSize: 14),
                  border: InputBorder.none,
                ),
                onSubmitted: (_) => _handleSendMessage(match, status),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: const BoxDecoration(
              color: AppColors.brandGreen,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.send_rounded, color: Colors.black, size: 20),
              onPressed: () => _handleSendMessage(match, status),
            ),
          ),
        ],
      ),
    );
  }

  void _handleSendMessage(MatchEntity match, UserStatus status) async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isAiTyping) return;

    _messageController.clear();

    // Check coins balance
    if (status.coinBalance < 20) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Insufficient coins — AI prediction costs up to 20 coins. Balance: ${status.coinBalance}'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Add user message
    final now = DateTime.now();
    ref.read(chatMessagesProvider.notifier).update((state) => [
          ...state,
          ChatMessage(text: text, isUser: true, time: now),
        ]);

    setState(() {
      _isAiTyping = true;
    });

    final res = await ref.read(generateAiPredictionNotifierProvider.notifier).generatePrediction(
      matchId: match.id,
      homeTeam: match.homeTeamName,
      awayTeam: match.awayTeamName,
      date: DateFormat('yyyy-MM-dd').format(match.kickoffTime.toLocal()),
      time: DateFormat('HH:mm').format(match.kickoffTime.toLocal()),
    );

    if (!mounted) return;

    setState(() {
      _isAiTyping = false;
    });

    if (res != null) {
      ref.read(chatMessagesProvider.notifier).update((state) => [
            ...state,
            ChatMessage(text: res.prediction.prediction, isUser: false, time: DateTime.now()),
          ]);
    } else {
      final error = ref.read(generateAiPredictionNotifierProvider).error ?? 'Failed to generate prediction';
      ref.read(chatMessagesProvider.notifier).update((state) => [
            ...state,
            ChatMessage(text: 'Sorry, I couldn\'t generate insights. Error: $error', isUser: false, time: DateTime.now()),
          ]);
    }
  }
}
