import '../../../../core/network/dio_client.dart';
import '../providers/sound_settings_provider.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/providers/user_status_provider.dart';
import '../../../../core/widgets/app_toast.dart';
import '../providers/manager_game_provider.dart';
import '../../data/datasources/manager_game_datasource.dart';
import '../widgets/result_dialog.dart';

class ManagerGamePage extends ConsumerStatefulWidget {
  const ManagerGamePage({super.key});

  @override
  ConsumerState<ManagerGamePage> createState() => _ManagerGamePageState();
}

class _ManagerGamePageState extends ConsumerState<ManagerGamePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(managerGameProvider.notifier).refresh();
    });
  }

  void _startTriviaClash(StartMatchResult startResult) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.95),
      pageBuilder: (context, anim1, anim2) {
        return _FootballTriviaOverlay(
          startResult: startResult,
          onFinished: () {
            ref.read(managerGameProvider.notifier).refresh();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(managerGameProvider);
    final userStatus = ref.watch(userStatusProvider).valueOrNull;
    final coinBalance = userStatus?.coinBalance ?? state.status?.coinBalance ?? 0;

    ref.listen(managerGameProvider, (_, next) {
      if (next.error != null) {
        AppToast.showError(context, next.error!);
        ref.read(managerGameProvider.notifier).clearError();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF09090B), Color(0xFF141417)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ── Header ──────────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 16, 12),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Football Trivia Clash',
                            style: AppTextStyles.titleMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Answer 5 questions to win up to 500 coins!',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Consumer(
                      builder: (context, ref, _) {
                        final soundEnabled = ref.watch(soundSettingsProvider);
                        return IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          icon: Icon(
                            soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                            color: soundEnabled ? const Color(0xFF00D264) : Colors.white60,
                            size: 20,
                          ),
                          tooltip: soundEnabled ? 'Mute Sounds' : 'Unmute Sounds',
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            ref.read(soundSettingsProvider.notifier).toggle();
                          },
                        );
                      },
                    ),
                    const SizedBox(width: 4),
                    // Coin balance
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF27272A),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            'assets/images/svg/coinicon.svg',
                            width: 14,
                            height: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$coinBalance',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // ── Main Lobby Hero Illustration & Play ─────────────────────────
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      // Modern 3-Stat Metric Row
                      Row(
                        children: [
                          _buildStatCard(
                            icon: Icons.quiz_outlined,
                            title: '5 Questions',
                            subtitle: 'Rapid Blitz',
                          ),
                          const SizedBox(width: 8),
                          _buildStatCard(
                            icon: Icons.timer_outlined,
                            title: '10 Seconds',
                            subtitle: 'Per Question',
                          ),
                          const SizedBox(width: 8),
                          _buildStatCard(
                            icon: Icons.emoji_events_outlined,
                            title: '500 Coins',
                            subtitle: 'Jackpot Prize',
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Glassmorphic Hero Challenge Card
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: const Color(0xFF2E2E32),
                              width: 1.2,
                            ),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1F1F23), Color(0xFF141417)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(22.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.08),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: const Color(0xFF2E2E32)),
                                      ),
                                      child: const Icon(
                                        Icons.psychology_rounded,
                                        size: 28,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'PROVE YOUR FOOTBALL IQ',
                                            style: AppTextStyles.titleMedium.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 0.8,
                                              fontSize: 15,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Fast, live football knowledge duel',
                                            style: AppTextStyles.bodySmall.copyWith(
                                              color: Colors.white60,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 20),

                                const Divider(color: Color(0xFF27272A), height: 1),

                                const SizedBox(height: 20),

                                Expanded(
                                  child: SingleChildScrollView(
                                    physics: const BouncingScrollPhysics(),
                                    child: Column(
                                      children: [
                                        _buildRuleRow(
                                          number: '1',
                                          title: '10 Seconds Blitz Timer',
                                          subtitle: 'Think fast and tap the correct option before the countdown ends.',
                                        ),
                                        const SizedBox(height: 16),
                                        _buildRuleRow(
                                          number: '2',
                                          title: 'Instant Explanations',
                                          subtitle: 'Learn historical football facts and match trivia after each answer.',
                                        ),
                                        const SizedBox(height: 16),
                                        _buildRuleRow(
                                          number: '3',
                                          title: 'Score 4/5 to Win Jackpot',
                                          subtitle: 'Answer 4 or 5 questions correctly to claim up to 500 coins instantly.',
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Match Cost & Play Action
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF18181B),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: const Color(0xFF27272A)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  'assets/images/svg/coinicon.svg',
                                  width: 18,
                                  height: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Entry Fee: ${state.status?.matchCost ?? 20} coins',
                                  style: AppTextStyles.titleSmall.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.black,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                onPressed: state.isLoading
                                    ? null
                                    : () async {
                                        final res = await ref
                                            .read(managerGameProvider.notifier)
                                            .startMatch('4-4-2', 'ATTACK');
                                        if (res != null) {
                                          _startTriviaClash(res);
                                        }
                                      },
                                child: state.isLoading
                                    ? const CircularProgressIndicator(color: Colors.black)
                                    : Text(
                                        'Start Trivia Clash',
                                        style: AppTextStyles.bodyLarge.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF141417),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF27272A)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: Colors.white70),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 9.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRuleRow({
    required String number,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF2E2E32)),
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTextStyles.bodySmall.copyWith(
                  color: Colors.white60,
                  fontSize: 11.5,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Interactive Football Trivia Overlay ────────────────────────────────────────

class _TriviaQuestion {
  final String category;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const _TriviaQuestion({
    required this.category,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

class _FootballTriviaOverlay extends ConsumerStatefulWidget {
  final StartMatchResult startResult;
  final VoidCallback onFinished;

  const _FootballTriviaOverlay({
    required this.startResult,
    required this.onFinished,
  });

  @override
  ConsumerState<_FootballTriviaOverlay> createState() => _FootballTriviaOverlayState();
}

class _FootballTriviaOverlayState extends ConsumerState<_FootballTriviaOverlay> {
  List<_TriviaQuestion> _selectedQuiz = [];
  bool _isLoadingQuestions = false;
  int _currentIndex = 0;
  int? _selectedAnswerIndex;
  bool _isAnswerRevealed = false;
  int _score = 0;
  int _timeLeft = 10;
  Timer? _timer;
  bool _isFinishing = false;
  bool _isTimedOut = false;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    if (widget.startResult.triviaQuestions.isNotEmpty) {
      _selectedQuiz = widget.startResult.triviaQuestions
          .map((q) => _TriviaQuestion(
                category: q.category.replaceAll(RegExp(r'[^a-zA-Z0-9\s&]'), '').trim(),
                question: q.question,
                options: q.options,
                correctIndex: q.correctIndex,
                explanation: q.explanation,
              ))
          .toList();
      _startTimer();
    } else {
      _fetchQuestionsFromWeb();
    }
  }

  Future<void> _fetchQuestionsFromWeb() async {
    setState(() => _isLoadingQuestions = true);
    try {
      final dio = ref.read(dioClientProvider);
      final res = await dio.get(
        'https://the-trivia-api.com/v2/questions?categories=sport_and_leisure&limit=5',
      );
      if (res.data is List && (res.data as List).isNotEmpty) {
        final list = (res.data as List).map((item) {
          final qText = (item['question'] is Map ? item['question']['text'] : item['question'])?.toString() ?? '';
          final correct = item['correctAnswer']?.toString() ?? '';
          final incorrect = (item['incorrectAnswers'] as List<dynamic>? ?? []).map((e) => e.toString()).toList();
          final allOpts = [correct, ...incorrect]..shuffle();
          return _TriviaQuestion(
            category: 'SPORTS TRIVIA',
            question: qText,
            options: allOpts,
            correctIndex: allOpts.indexOf(correct),
            explanation: 'The correct answer is $correct.',
          );
        }).toList();

        if (mounted) {
          setState(() {
            _selectedQuiz = list;
            _isLoadingQuestions = false;
          });
          _startTimer();
          return;
        }
      }
    } catch (_) {}

    try {
      final dio = ref.read(dioClientProvider);
      final res = await dio.get('https://opentdb.com/api.php?amount=5&category=21&type=multiple');
      final results = res.data?['results'] as List<dynamic>?;
      if (results != null && results.isNotEmpty) {
        final list = results.map((item) {
          final qText = item['question']?.toString() ?? '';
          final correct = item['correct_answer']?.toString() ?? '';
          final incorrect = (item['incorrect_answers'] as List<dynamic>? ?? []).map((e) => e.toString()).toList();
          final allOpts = [correct, ...incorrect]..shuffle();
          return _TriviaQuestion(
            category: 'SPORTS & FOOTBALL',
            question: qText.replaceAll('&quot;', '"').replaceAll('&#039;', "'").replaceAll('&amp;', '&'),
            options: allOpts.map((o) => o.replaceAll('&quot;', '"').replaceAll('&#039;', "'").replaceAll('&amp;', '&')).toList(),
            correctIndex: allOpts.indexOf(correct),
            explanation: 'The correct answer is $correct.',
          );
        }).toList();

        if (mounted) {
          setState(() {
            _selectedQuiz = list;
            _isLoadingQuestions = false;
          });
          _startTimer();
          return;
        }
      }
    } catch (_) {}

    if (mounted) {
      setState(() => _isLoadingQuestions = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _timeLeft = 10);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 1) {
        setState(() => _timeLeft--);
        if (_timeLeft <= 3) {
          _playSound('audio/trivia_tick.wav');
        }
      } else {
        _timer?.cancel();
        _onTimeExpired();
      }
    });
  }

  void _playSound(String assetPath) async {
    final soundEnabled = ref.read(soundSettingsProvider);
    if (!soundEnabled) return;
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource(assetPath));
    } catch (_) {}
  }

  void _onTimeExpired() {
    if (_isAnswerRevealed || _isTimedOut) return;
    _timer?.cancel();
    HapticFeedback.heavyImpact();
    _playSound('audio/trivia_timeout.wav');
    setState(() {
      _isTimedOut = true;
      _isAnswerRevealed = true;
      _selectedAnswerIndex = -1;
    });
  }

  void _onAnswerSelected(int index) {
    if (_isAnswerRevealed) return;

    _timer?.cancel();
    final isCorrect = index == _selectedQuiz[_currentIndex].correctIndex;

    if (isCorrect) {
      HapticFeedback.heavyImpact();
      _playSound('audio/trivia_correct.wav');
      _score++;
    } else {
      HapticFeedback.mediumImpact();
      _playSound('audio/trivia_wrong.wav');
    }

    setState(() {
      _selectedAnswerIndex = index;
      _isAnswerRevealed = true;
    });

    _advanceAfterDelay();
  }

  void _advanceAfterDelay() {
    Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      if (_currentIndex < _selectedQuiz.length - 1) {
        setState(() {
          _currentIndex++;
          _selectedAnswerIndex = null;
          _isAnswerRevealed = false;
        });
        _startTimer();
      } else {
        _finishGame();
      }
    });
  }

  void _finishGame() async {
    setState(() => _isFinishing = true);

    final result = await ref.read(managerGameProvider.notifier).finishMatch();
    if (!mounted) return;

    setState(() => _isFinishing = false);
    Navigator.of(context).pop();

    final isWin = _score >= 4;
    final coinsWon = _score == 5 ? 500 : (_score == 4 ? 300 : (_score == 3 ? 100 : 0));

    if (result != null) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => ResultDialog(
          segment: isWin ? r'$5+500coins' : 'lost_all',
          coinsWon: coinsWon,
          message: isWin
              ? 'Genius Football IQ! You scored $_score/5 correct and won $coinsWon Coins!'
              : 'You scored $_score/5 correct. Score 4/5 or 5/5 next time to unlock the 500 coins jackpot!',
        ),
      ).then((_) => widget.onFinished());
    } else {
      widget.onFinished();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedQuiz.isEmpty || _isLoadingQuestions) {
      return Scaffold(
        backgroundColor: Colors.black.withValues(alpha: 0.95),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              CircularProgressIndicator(color: Color(0xFFDFFF00)),
              SizedBox(height: 16),
              Text(
                'Fetching live questions from the web...',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    final q = _selectedQuiz[_currentIndex];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // ── Top Header ──────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.close_rounded, color: Colors.white),
                            onPressed: () {
                              if (_currentIndex == 0 && _selectedAnswerIndex == null) {
                                ref.read(managerGameProvider.notifier).cancelMatch(widget.startResult.matchId);
                                AppToast.showInfo(context, 'Match cancelled. 20 coins refunded!');
                              }
                              Navigator.of(context).pop();
                              widget.onFinished();
                            },
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'QUESTION ${_currentIndex + 1}/5',
                            style: AppTextStyles.titleMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                      // Timer Pill
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: _timeLeft <= 3
                              ? Colors.red.withValues(alpha: 0.15)
                              : Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _timeLeft <= 3 ? Colors.redAccent : const Color(0xFF27272A),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.timer_outlined,
                              size: 16,
                              color: _timeLeft <= 3 ? Colors.redAccent : Colors.white,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${_timeLeft}s',
                              style: TextStyle(
                                color: _timeLeft <= 3 ? Colors.redAccent : Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Progress Bar ────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (_currentIndex + 1) / 5.0,
                      backgroundColor: const Color(0xFF27272A),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      minHeight: 4,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ── Score & Category Pill ───────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF27272A)),
                        ),
                        child: Text(
                          q.category,
                          style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        'SCORE: $_score/5',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ── Question Card ───────────────────────────────────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: const Color(0xFF141417),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: const Color(0xFF27272A)),
                          ),
                          child: Text(
                            q.question,
                            style: AppTextStyles.titleMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              height: 1.35,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── 4 Option Cards ──────────────────────────────────
                        Expanded(
                          child: ListView.separated(
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: q.options.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 10),
                            itemBuilder: (context, idx) {
                              final option = q.options[idx];
                              final isSelected = _selectedAnswerIndex == idx;
                              final isCorrect = idx == q.correctIndex;

                              Color bg = const Color(0xFF1F1F23);
                              Color border = const Color(0xFF27272A);
                              Color textColor = Colors.white;

                              if (_isAnswerRevealed) {
                                if (isCorrect) {
                                  bg = const Color(0xFF10B981).withValues(alpha: 0.2);
                                  border = const Color(0xFF10B981);
                                  textColor = const Color(0xFF34D399);
                                } else if (isSelected) {
                                  bg = const Color(0xFFF43F5E).withValues(alpha: 0.2);
                                  border = const Color(0xFFF43F5E);
                                  textColor = const Color(0xFFFB7185);
                                }
                              }

                              return InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: _isAnswerRevealed ? null : () => _onAnswerSelected(idx),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                                  decoration: BoxDecoration(
                                    color: bg,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: border, width: isSelected || (_isAnswerRevealed && isCorrect) ? 1.5 : 1),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.06),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(
                                            String.fromCharCode(65 + idx),
                                            style: TextStyle(
                                              color: textColor,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Text(
                                          option,
                                          style: AppTextStyles.bodyMedium.copyWith(
                                            color: textColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      if (_isAnswerRevealed && isCorrect)
                                        const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 20)
                                      else if (_isAnswerRevealed && isSelected && !isCorrect)
                                        const Icon(Icons.cancel_rounded, color: Color(0xFFF43F5E), size: 20),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        // Explanation pill
                        if (_isAnswerRevealed)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFF27272A)),
                              ),
                              child: Text(
                                q.explanation,
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // ── Game Over on Time Out Overlay ─────────────────────────────
            if (_isTimedOut)
              Positioned.fill(
                child: Container(
                  color: Colors.black87,
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.redAccent.withValues(alpha: 0.4),
                              width: 1.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.timer_off_outlined,
                            color: Colors.redAccent,
                            size: 52,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'GAME OVER',
                          style: AppTextStyles.headlineMedium.copyWith(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'TIME EXPIRED\nYou did not answer within 10 seconds.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 28),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                            onPressed: _finishGame,
                            child: Text(
                              'Exit Match',
                              style: AppTextStyles.bodyLarge.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // ── Match Finishing Progress Overlay ────────────────────────────
            if (_isFinishing)
              Positioned.fill(
                child: Container(
                  color: Colors.black87,
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: Colors.white),
                        SizedBox(height: 16),
                        Text(
                          'Calculating final score & rewards...',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
