import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/providers/user_status_provider.dart';
import '../../../matches/domain/entities/match_entity.dart';
import '../../../matches/presentation/widgets/team_logo.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/ai_predictions_provider.dart';
import '../../data/models/ai_prediction_model.dart';
import '../widgets/prediction_bar_chart.dart';

enum MessageType { text, graph, loading }

class ChatBubbleMessage {
  final String text;
  final bool isUser;
  final DateTime time;
  final MessageType type;
  final GenerateAiPredictionResult? predictionResult;

  const ChatBubbleMessage({
    required this.text,
    required this.isUser,
    required this.time,
    this.type = MessageType.text,
    this.predictionResult,
  });
}

class AiChatPage extends ConsumerStatefulWidget {
  final MatchEntity match;

  const AiChatPage({super.key, required this.match});

  @override
  ConsumerState<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends ConsumerState<AiChatPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatBubbleMessage> _messages = [];
  bool _isInitLoaded = false;
  GenerateAiPredictionResult? _cachedResult;

  final List<String> _suggestions = [
    '📊 Match Prediction',
    '📈 Recent Form',
    '⚔️ Head-to-Head',
    '🔥 Attack & Defence',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.match.status == MatchStatus.finished) {
      _messages.add(
        ChatBubbleMessage(
          text: "This match has already ended. AI predictions and chats are only available for live matches or upcoming matches that are about to start. Please try analyzing an active match!",
          isUser: false,
          time: DateTime.now(),
        ),
      );
    } else {
      _messages.add(
        ChatBubbleMessage(
          text: "Hello! I can help you analyze the upcoming match between ${widget.match.homeTeamName} and ${widget.match.awayTeamName}.\n\nSelect a suggestion below to begin, or type a custom question!\n\nNote: Each prediction costs 20 coins.",
          isUser: false,
          time: DateTime.now(),
        ),
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitLoaded) {
      final user = ref.read(authNotifierProvider).user;
      final displayName = user?.displayName ?? 'there';
      
      setState(() {
        if (widget.match.status == MatchStatus.finished) {
          _messages[0] = ChatBubbleMessage(
            text: "Hello $displayName! This match has already ended. AI predictions and chats are only available for live matches or upcoming matches that are about to start. Please select a live match or a match that is about to start.",
            isUser: false,
            time: DateTime.now(),
          );
        } else {
          _messages[0] = ChatBubbleMessage(
            text: "Hello $displayName! I can help you analyze the match between ${widget.match.homeTeamName} and ${widget.match.awayTeamName}.\n\nSelect a suggestion below to begin, or type a custom question!\n\nNote: Each prediction costs 20 coins.",
            isUser: false,
            time: DateTime.now(),
          );
        }
      });
      _isInitLoaded = true;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleSubmitted(String text) async {
    if (text.trim().isEmpty) return;
    _textController.clear();
    
    if (widget.match.status == MatchStatus.finished) {
      setState(() {
        _messages.add(ChatBubbleMessage(
          text: text,
          isUser: true,
          time: DateTime.now(),
        ));
        _messages.add(ChatBubbleMessage(
          text: "This match has already ended. AI predictions and chats are only available for live matches or upcoming matches that are about to start. Please try selecting an active match!",
          isUser: false,
          time: DateTime.now(),
        ));
      });
      _scrollToBottom();
      return;
    }

    // Add user message
    setState(() {
      _messages.add(ChatBubbleMessage(
        text: text,
        isUser: true,
        time: DateTime.now(),
      ));
      // Add loading state
      _messages.add(ChatBubbleMessage(
        text: 'Typing...',
        isUser: false,
        time: DateTime.now(),
        type: MessageType.loading,
      ));
    });
    _scrollToBottom();

    // Perform AI prediction fetch
    final localTime = widget.match.kickoffTime.toLocal();
    GenerateAiPredictionResult? result = _cachedResult;
    
    if (result == null) {
      try {
        result = await ref.read(generateAiPredictionNotifierProvider.notifier).generatePrediction(
          matchId: widget.match.id.toString(),
          homeTeam: widget.match.homeTeamName,
          awayTeam: widget.match.awayTeamName,
          date: DateFormat('yyyy-MM-dd').format(localTime),
          time: DateFormat('HH:mm').format(localTime),
        );
        _cachedResult = result;
      } catch (e) {
        debugPrint("[AiChatPage] Fetch error: $e");
      }
    }

    // Remove loading indicator
    setState(() {
      _messages.removeWhere((msg) => msg.type == MessageType.loading);
    });

    if (result == null) {
      setState(() {
        _messages.add(ChatBubbleMessage(
          text: "I was unable to retrieve prediction data for this match. Please verify your coins balance or try again later.",
          isUser: false,
          time: DateTime.now(),
        ));
      });
      _scrollToBottom();
      return;
    }

    final data = result.result;

    // Check if user prompt is non-football or non-match related
    final lowerText = text.toLowerCase();
    final nonFootballWords = [
      'crypto', 'bitcoin', 'eth', 'weather', 'recipe', 'cooking', 'code',
      'javascript', 'python', 'flutter', 'math', 'calc', 'history', 'movie',
      'song', 'music', 'politic', 'president', 'car', 'stock'
    ];
    final isUnrelated = nonFootballWords.any((w) => lowerText.contains(w));

    if (isUnrelated) {
      setState(() {
        _messages.add(ChatBubbleMessage(
          text: "I am a specialized football AI analyst for TickSport. I can only answer questions related to football, team performance, match tactics, and fixture predictions for ${widget.match.homeTeamName} vs ${widget.match.awayTeamName}. Please ask a football-related question!",
          isUser: false,
          time: DateTime.now(),
        ));
      });
      _scrollToBottom();
      return;
    }

    // 1. FIRST: Show the Win Probability Map Graph (PredictionBarChart)
    _showGraphMessage(result);

    // 2. THEN: Provide the detailed prompt response explaining why that particular club will win or fail
    String winnerName = data.prediction == 'HOME_WIN'
        ? widget.match.homeTeamName
        : (data.prediction == 'AWAY_WIN' ? widget.match.awayTeamName : 'Draw');
    
    String reasoningHeader = data.prediction == 'DRAW'
        ? "⚖️ **MATCH OUTCOME: LIKELY DRAW (${data.drawProbability}%)**"
        : "🏆 **MATCH OUTCOME: ${winnerName.toUpperCase()} WIN PREDICTED (${data.prediction == 'HOME_WIN' ? data.homeTeam.winProbability : data.awayTeam.winProbability}%)**";

    String aiResponse = "";
    if (lowerText.contains('form') || lowerText.contains('recent')) {
      aiResponse = "$reasoningHeader\n\n"
          "📈 **Graph & Form Analysis**:\n"
          "• **${widget.match.homeTeamName} Form**: ${data.homeTeam.recentForm} (${data.homeTeam.winProbability}% win chance)\n"
          "• **${widget.match.awayTeamName} Form**: ${data.awayTeam.recentForm} (${data.awayTeam.winProbability}% win chance)\n\n"
          "📝 **Why this club will ${data.prediction == 'DRAW' ? 'draw' : 'win/fail'}**:\n${data.analysis}";
    } else if (lowerText.contains('head') || lowerText.contains('h2h') || lowerText.contains('meet')) {
      aiResponse = "$reasoningHeader\n\n"
          "⚔️ **Head-to-Head Breakdown**:\n${data.headToHeadSummary}\n\n"
          "📝 **Key Factor Explanation**:\n${data.analysis}";
    } else {
      aiResponse = "$reasoningHeader\n\n"
          "📊 **Graph Win Breakdown**:\n"
          "• ${widget.match.homeTeamName}: ${data.homeTeam.winProbability}%\n"
          "• Draw: ${data.drawProbability}%\n"
          "• ${widget.match.awayTeamName}: ${data.awayTeam.winProbability}%\n\n"
          "💡 **Why ${winnerName} is predicted to ${data.prediction == 'DRAW' ? 'end in a draw' : 'win and how the rival fails'}**:\n"
          "${data.analysis}\n\n"
          "🔑 **Key Game Drivers**:\n"
          "${data.keyFactors.map((f) => '• $f').join('\n')}";
    }

    setState(() {
      _messages.add(ChatBubbleMessage(
        text: aiResponse,
        isUser: false,
        time: DateTime.now(),
        predictionResult: result,
      ));
    });
    _scrollToBottom();
  }

  void _showGraphMessage(GenerateAiPredictionResult result) {
    setState(() {
      _messages.add(ChatBubbleMessage(
        text: "Prediction Graph",
        isUser: false,
        time: DateTime.now(),
        type: MessageType.graph,
        predictionResult: result,
      ));
    });
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final statusAsync = ref.watch(userStatusProvider);
    final currentBalance = statusAsync.valueOrNull?.coinBalance ?? 0;
    final inputBg = isDark ? const Color(0xFF1F1F23) : const Color(0xFFEEF2F6);
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "AI Predict Center",
              style: AppTextStyles.titleMedium.copyWith(color: textPrimary, fontWeight: FontWeight.bold),
            ),
            Text(
              "Steaua vs Tunari Match Chat",
              style: AppTextStyles.labelSmall.copyWith(color: textSecondary),
            ),
          ],
        ),
        backgroundColor: surfaceColor,
        elevation: 0,
        actions: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.brandBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.brandBlue.withValues(alpha: 0.15)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    'assets/images/svg/coinicon.svg',
                    width: 14,
                    height: 14,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    "$currentBalance",
                    style: AppTextStyles.labelSmall.copyWith(
                      color: textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "60",
                  style: AppTextStyles.labelSmall.copyWith(
                    color: textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                SvgPicture.asset(
                  'assets/images/svg/coinicon.svg',
                  width: 14,
                  height: 14,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: "Prompt History",
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
        ],
      ),
      endDrawer: _buildEndDrawer(surfaceColor, textPrimary, textSecondary),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF09090B), const Color(0xFF141417)]
                : [const Color(0xFFE6EFF5), const Color(0xFFF4F6F9)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            // Beautiful Match Header Card at the top under AppBar
            _buildMatchHeaderCard(isDark, textPrimary, textSecondary),

            // Chat Messages ListView
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  return _buildMessageRow(msg, isDark, textPrimary, textSecondary);
                },
              ),
            ),

            // Optional Suggestion Chips Bar
            _buildSuggestionsList(isDark),

            // Chat Input Box
            _buildInputArea(isDark, surfaceColor, textPrimary, textSecondary, inputBg),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchHeaderCard(bool isDark, Color textPrimary, Color textSecondary) {
    final localTime = widget.match.kickoffTime.toLocal();
    final dateStr = DateFormat('d MMM · HH:mm').format(localTime);
    final isLive = widget.match.status == MatchStatus.live;
    final minuteStr = widget.match.minute != null ? "${widget.match.minute}'" : 'LIVE';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF18181B) : const Color(0xEAF0F4F8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Home Team
              Expanded(
                child: Column(
                  children: [
                    TeamLogo(url: widget.match.homeTeamLogo, size: 40),
                    const SizedBox(height: 6),
                    Text(
                      widget.match.homeTeamName,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // VS Block
              Column(
                children: [
                  if (isLive) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        minuteStr,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                  Text(
                    widget.match.status == MatchStatus.finished
                        ? "${widget.match.homeScore ?? 0} - ${widget.match.awayScore ?? 0}"
                        : (isLive
                            ? "${widget.match.homeScore ?? 0} - ${widget.match.awayScore ?? 0}"
                            : 'VS'),
                    style: AppTextStyles.titleLarge.copyWith(
                      color: textPrimary,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dateStr,
                    style: AppTextStyles.labelSmall.copyWith(color: textSecondary),
                  ),
                ],
              ),

              // Away Team
              Expanded(
                child: Column(
                  children: [
                    TeamLogo(url: widget.match.awayTeamLogo, size: 40),
                    const SizedBox(height: 6),
                    Text(
                      widget.match.awayTeamName,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            widget.match.leagueName,
            style: AppTextStyles.labelSmall.copyWith(color: textSecondary.withValues(alpha: 0.8)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMessageRow(
    ChatBubbleMessage msg,
    bool isDark,
    Color textPrimary,
    Color textSecondary,
  ) {
    if (msg.type == MessageType.graph && msg.predictionResult != null) {
      return _buildGraphMessageBubble(msg.predictionResult!, isDark, textPrimary);
    }

    final isUser = msg.isUser;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.brandBlue.withValues(alpha: 0.1),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.brandBlue.withValues(alpha: 0.2)),
              ),
              child: const Center(
                child: Icon(
                  Icons.smart_toy_rounded,
                  color: AppColors.brandBlue,
                  size: 16,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: isUser
                    ? const LinearGradient(
                        colors: [Color(0xFFFFFFFF), Color(0xFFD4D4D8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: isUser
                    ? null
                    : (isDark ? const Color(0xFF18181B) : const Color(0xFFE5ECF4)),
                border: !isUser && isDark
                    ? Border.all(color: Colors.white.withValues(alpha: 0.05))
                    : null,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (msg.type == MessageType.loading)
                    _buildTypingIndicator(isDark)
                  else
                    Text(
                      msg.text,
                      style: GoogleFonts.inter(
                        color: isUser ? Colors.black : textPrimary,
                        fontSize: 13.5,
                        height: 1.5,
                      ),
                    ),
                  
                  // View Graph option button inside AI text responses
                  if (!isUser && msg.type == MessageType.text && msg.predictionResult != null && widget.match.status != MatchStatus.finished) ...[
                    const SizedBox(height: 12),
                    Divider(
                      height: 1,
                      color: isDark ? Colors.white12 : Colors.black12,
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () => _showGraphMessage(msg.predictionResult!),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.brandBlue.withValues(alpha: 0.4)),
                          color: AppColors.brandBlue.withValues(alpha: 0.08),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.bar_chart_rounded,
                              color: AppColors.brandBlue,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "View Prediction Graph",
                              style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.brandBlue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isDark ? Colors.white12 : Colors.black12,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.person_rounded,
                  color: AppColors.brandBlue,
                  size: 16,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypingIndicator(bool isDark) {
    return SizedBox(
      width: 40,
      height: 16,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(3, (index) {
          return const _LoaderDot();
        }),
      ),
    );
  }

  Widget _buildGraphMessageBubble(
    GenerateAiPredictionResult result,
    bool isDark,
    Color textPrimary,
  ) {
    final r = result.result;
    final borderColor = isDark 
        ? const Color(0xFF27272A)
        : const Color(0xFF0072FF).withValues(alpha: 0.1);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Center(
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxHeight: 360),
          margin: const EdgeInsets.only(left: 32, right: 8),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF18181B) : const Color(0xEAF3F7FA),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: AppColors.brandBlue.withValues(alpha: 0.1),
                blurRadius: 10,
                spreadRadius: 1,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "AI WIN PROBABILITY GRAPH",
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.brandBlue,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: PredictionBarChart(
                        homeWin: r.homeTeam.winProbability,
                        draw: r.drawProbability,
                        awayWin: r.awayTeam.winProbability,
                        prediction: r.prediction,
                        homeRecentForm: r.homeTeam.recentForm,
                        awayRecentForm: r.awayTeam.recentForm,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionsList(bool isDark) {
    if (widget.match.status == MatchStatus.finished) {
      return const SizedBox();
    }
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _suggestions.length,
        itemBuilder: (context, index) {
          final text = _suggestions[index];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ActionChip(
              label: Text(
                text,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white.withValues(alpha: 0.8) : Colors.black87,
                ),
              ),
              backgroundColor: isDark ? const Color(0xFF18181B) : const Color(0xFFE5ECF4),
              side: BorderSide(
                color: isDark ? Colors.white.withValues(alpha: 0.12) : Colors.black.withValues(alpha: 0.12),
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              onPressed: () => _handleSubmitted(text.substring(2).trim()),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEndDrawer(Color surfaceColor, Color textPrimary, Color textSecondary) {
    final userPrompts = _messages.where((m) => m.isUser).toList();

    return Drawer(
      backgroundColor: surfaceColor,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Theme.of(context).brightness == Brightness.dark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1),
                  ),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.history_rounded, color: AppColors.brandBlue),
                  const SizedBox(width: 8),
                  Text(
                    "Prompt History",
                    style: AppTextStyles.titleMedium.copyWith(
                      color: textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: userPrompts.isEmpty
                  ? Center(
                      child: Text(
                        "No prompts sent yet.",
                        style: AppTextStyles.bodyMedium.copyWith(color: textSecondary),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: userPrompts.length,
                      itemBuilder: (context, index) {
                        final prompt = userPrompts[index];
                        return Card(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF1F1F23)
                              : const Color(0xFFEEF2F6),
                          elevation: 0,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).pop(); // Close drawer
                              final msgIndex = _messages.indexOf(prompt);
                              if (msgIndex != -1) {
                                final position = msgIndex * 90.0;
                                _scrollController.animateTo(
                                  position.clamp(0.0, _scrollController.position.maxScrollExtent),
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.easeInOut,
                                );
                              }
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    prompt.text,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    DateFormat('HH:mm').format(prompt.time),
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea(
    bool isDark,
    Color surfaceColor,
    Color textPrimary,
    Color textSecondary,
    Color inputBg,
  ) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final bottomPad = bottomInset > 0 ? 0.0 : MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomPad),
      decoration: BoxDecoration(
        color: surfaceColor,
        border: Border(
          top: BorderSide(
            color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: inputBg,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      enabled: widget.match.status != MatchStatus.finished,
                      style: GoogleFonts.inter(color: textPrimary, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: widget.match.status == MatchStatus.finished
                            ? "Chat disabled (match ended)"
                            : "Type a message...",
                        hintStyle: GoogleFonts.inter(color: textSecondary, fontSize: 14),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        filled: false,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onSubmitted: _handleSubmitted,
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              gradient: widget.match.status == MatchStatus.finished
                  ? const LinearGradient(
                      colors: [Colors.grey, Colors.blueGrey],
                    )
                  : const LinearGradient(
                      colors: [Color(0xFFFFFFFF), Color(0xFFD4D4D8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              onPressed: widget.match.status == MatchStatus.finished
                  ? null
                  : () => _handleSubmitted(_textController.text),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoaderDot extends StatefulWidget {
  const _LoaderDot();

  @override
  State<_LoaderDot> createState() => _LoaderDotState();
}

class _LoaderDotState extends State<_LoaderDot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.2, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Opacity(
          opacity: _animation.value,
          child: Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.brandBlue,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}
