import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../config/env/app_env.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/network/dio_client.dart';
import '../../../matches/domain/entities/tournament_entity.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Data structures
// ─────────────────────────────────────────────────────────────────────────────

class _StandingTeam {
  final int rank;
  final String name;
  final String logo;
  final int played, won, drawn, lost, goalDiff, points;
  final String form;

  const _StandingTeam({
    required this.rank,
    required this.name,
    required this.logo,
    required this.played,
    required this.won,
    required this.drawn,
    required this.lost,
    required this.goalDiff,
    required this.points,
    required this.form,
  });

  factory _StandingTeam.fromJson(Map<String, dynamic> j) => _StandingTeam(
        rank: (j['rank'] as num? ?? 0).toInt(),
        name: j['name'] as String? ?? '',
        logo: j['logo'] as String? ?? '',
        played: (j['played'] as num? ?? 0).toInt(),
        won: (j['won'] as num? ?? 0).toInt(),
        drawn: (j['drawn'] as num? ?? 0).toInt(),
        lost: (j['lost'] as num? ?? 0).toInt(),
        goalDiff: (j['goalDiff'] as num? ?? 0).toInt(),
        points: (j['points'] as num? ?? 0).toInt(),
        form: j['form'] as String? ?? '',
      );
}

class _StandingGroup {
  final String name;
  final List<_StandingTeam> teams;
  const _StandingGroup({required this.name, required this.teams});
}

class _BracketMatch {
  final String round;
  final String homeTeam, awayTeam;
  final String? homeLogo, awayLogo;
  final int? homeScore, awayScore;
  final String status;
  final String date;

  const _BracketMatch({
    required this.round,
    required this.homeTeam,
    required this.awayTeam,
    this.homeLogo,
    this.awayLogo,
    this.homeScore,
    this.awayScore,
    required this.status,
    required this.date,
  });

  factory _BracketMatch.fromJson(Map<String, dynamic> j) {
    final home = j['home'] as Map<String, dynamic>? ?? {};
    final away = j['away'] as Map<String, dynamic>? ?? {};
    final score = j['score'] as Map<String, dynamic>? ?? {};
    final ft = score['fulltime'] as Map<String, dynamic>? ?? {};
    return _BracketMatch(
      round: j['round'] as String? ?? '',
      homeTeam: home['name'] as String? ?? 'TBD',
      awayTeam: away['name'] as String? ?? 'TBD',
      homeLogo: home['logo'] as String?,
      awayLogo: away['logo'] as String?,
      homeScore: ft['home'] as int?,
      awayScore: ft['away'] as int?,
      status: j['status'] as String? ?? '',
      date: j['date'] as String? ?? '',
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Round ordering helper
// ─────────────────────────────────────────────────────────────────────────────

int _roundOrder(String round) {
  final r = round.toLowerCase();
  if (r.contains('quarter')) return 1;
  if (r.contains('semi')) return 2;
  if (r.contains('3rd') || r.contains('third')) return 3;
  if (r.contains('final')) return 4;
  return 0;
}

// ─────────────────────────────────────────────────────────────────────────────
// TournamentDetailPage
// ─────────────────────────────────────────────────────────────────────────────

class TournamentDetailPage extends ConsumerStatefulWidget {
  final TournamentEntity tournament;
  const TournamentDetailPage({super.key, required this.tournament});

  @override
  ConsumerState<TournamentDetailPage> createState() => _TournamentDetailPageState();
}

class _TournamentDetailPageState extends ConsumerState<TournamentDetailPage>
    with TickerProviderStateMixin {
  late TabController _tabCtrl;
  int _tabCount = 2;

  String _resolveUrl(String url) {
    if (url.contains('localhost') || url.contains('127.0.0.1')) {
      try {
        final baseUri = Uri.parse(AppEnv.apiBaseUrl);
        final imageUri = Uri.parse(url);
        return imageUri
            .replace(host: baseUri.host, port: baseUri.port)
            .toString();
      } catch (_) {
        return url;
      }
    }
    return url;
  }

  bool _loadingStandings = true;
  bool _loadingBracket = true;
  String? _standingsError;
  String? _bracketError;
  List<_StandingGroup> _standingGroups = [];
  List<_BracketMatch> _bracketMatches = [];
  bool _hasBracket = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _tabCount, vsync: this);
    if (widget.tournament.apiLeagueId != null) {
      _loadStandings();
      _loadBracket();
    } else {
      setState(() {
        _loadingStandings = false;
        _loadingBracket = false;
        _standingsError = 'No API league ID configured for this tournament.';
        _bracketError = 'No API league ID configured for this tournament.';
      });
    }
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadStandings() async {
    setState(() {
      _loadingStandings = true;
      _standingsError = null;
    });
    try {
      final dio = ref.read(dioClientProvider);
      final res = await dio.get(
        '/matches/standings/${widget.tournament.apiLeagueId}',
      );
      final raw = res.data as Map<String, dynamic>? ?? {};
      final rawGroups = raw['groups'] as List? ?? [];
      final groups = rawGroups.map((g) {
        final groupMap = g as Map<String, dynamic>;
        final teams = (groupMap['teams'] as List? ?? [])
            .map((t) => _StandingTeam.fromJson(t as Map<String, dynamic>))
            .toList();
        return _StandingGroup(name: groupMap['name'] as String? ?? '', teams: teams);
      }).toList();

      if (mounted) {
        setState(() {
          _standingGroups = groups;
          _loadingStandings = false;
        });
      }
    } catch (e) {
      debugPrint('[TournamentDetail] Standings error: $e');
      if (mounted) {
        setState(() {
          _standingsError = 'Could not load standings.';
          _loadingStandings = false;
        });
      }
    }
  }

  Future<void> _loadBracket() async {
    setState(() {
      _loadingBracket = true;
      _bracketError = null;
    });
    try {
      final dio = ref.read(dioClientProvider);
      final res = await dio.get(
        '/matches/bracket/${widget.tournament.apiLeagueId}',
      );
      final list = res.data as List? ?? [];
      final matches = list
          .map((m) => _BracketMatch.fromJson(m as Map<String, dynamic>))
          .toList();

      if (mounted) {
        setState(() {
          _bracketMatches = matches;
          _hasBracket = matches.isNotEmpty;
          _loadingBracket = false;

          final newCount = _hasBracket ? 2 : 1;
          if (newCount != _tabCount) {
            _tabCtrl.dispose();
            _tabCount = newCount;
            _tabCtrl = TabController(length: _tabCount, vsync: this);
          }
        });
      }
    } catch (e) {
      debugPrint('[TournamentDetail] Bracket error: $e');
      if (mounted) {
        setState(() {
          _bracketError = 'Could not load bracket data.';
          _hasBracket = false;
          _loadingBracket = false;

          const newCount = 1;
          if (newCount != _tabCount) {
            _tabCtrl.dispose();
            _tabCount = newCount;
            _tabCtrl = TabController(length: _tabCount, vsync: this);
          }
        });
      }
    }
  }

  Color get _glowColor {
    try {
      final hex = widget.tournament.color
          .replaceAll('#', '')
          .replaceAll('0x', '')
          .replaceAll('0X', '');
      final padded = hex.length == 6 ? 'FF$hex' : hex;
      return Color(int.parse(padded, radix: 16));
    } catch (_) {
      return const Color(0xFF3D195B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final glow = _glowColor;

    return Scaffold(
      backgroundColor: const Color(0xFF041122),
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: const Color(0xFF041122),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                widget.tournament.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  shadows: [Shadow(blurRadius: 8)],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: _resolveUrl(widget.tournament.imageUrl),
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => Container(
                      color: glow.withValues(alpha: 0.15),
                      child: Icon(
                        Icons.emoji_events_rounded,
                        size: 72,
                        color: glow.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          const Color(0xFF041122).withValues(alpha: 0.9),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: Container(
                color: const Color(0xFF041122),
                child: TabBar(
                  controller: _tabCtrl,
                  indicatorColor: glow,
                  indicatorWeight: 3,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white38,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  tabs: [
                    const Tab(text: 'Standings'),
                    if (_tabCount == 2) const Tab(text: 'Bracket / KO'),
                  ],
                ),
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _StandingsTab(
              loading: _loadingStandings,
              error: _standingsError,
              groups: _standingGroups,
              glowColor: glow,
              onRetry: _loadStandings,
            ),
            if (_tabCount == 2)
              _BracketTab(
                loading: _loadingBracket,
                error: _bracketError,
                matches: _bracketMatches,
                hasBracket: _hasBracket,
                glowColor: glow,
                onRetry: _loadBracket,
              ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Standings Tab
// ─────────────────────────────────────────────────────────────────────────────

class _StandingsTab extends StatelessWidget {
  final bool loading;
  final String? error;
  final List<_StandingGroup> groups;
  final Color glowColor;
  final VoidCallback onRetry;

  const _StandingsTab({
    required this.loading,
    required this.error,
    required this.groups,
    required this.glowColor,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(glowColor),
          strokeWidth: 2.5,
        ),
      );
    }

    if (error != null) {
      return _ErrorState(message: error!, onRetry: onRetry);
    }

    if (groups.isEmpty) {
      return _EmptyState(
        icon: Icons.table_chart_outlined,
        message: 'No standings available for this tournament.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: groups.length,
      itemBuilder: (context, gi) {
        final group = groups[gi];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (group.name.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  group.name,
                  style: AppTextStyles.titleSmall.copyWith(
                    color: glowColor,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
            _StandingsTable(teams: group.teams, glowColor: glowColor),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}

class _StandingsTable extends StatelessWidget {
  final List<_StandingTeam> teams;
  final Color glowColor;

  const _StandingsTable({required this.teams, required this.glowColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          // Header row
          _TableHeader(glowColor: glowColor),
          const Divider(color: Colors.white12, height: 1),
          // Team rows
          ...teams.asMap().entries.map((e) {
            final isLast = e.key == teams.length - 1;
            return Column(
              children: [
                _TeamRow(team: e.value, glowColor: glowColor, index: e.key),
                if (!isLast) const Divider(color: Colors.white12, height: 1),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  final Color glowColor;
  const _TableHeader({required this.glowColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          const SizedBox(width: 24, child: Text('#', style: TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.bold))),
          const Expanded(child: Text('Club', style: TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.bold))),
          _HeaderCell('P'),
          _HeaderCell('W'),
          _HeaderCell('D'),
          _HeaderCell('L'),
          _HeaderCell('GD'),
          _HeaderCell('Pts', highlight: true),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  final bool highlight;
  const _HeaderCell(this.text, {this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 30,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: highlight ? Colors.white : Colors.white38,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _TeamRow extends StatelessWidget {
  final _StandingTeam team;
  final Color glowColor;
  final int index;

  const _TeamRow({required this.team, required this.glowColor, required this.index});

  @override
  Widget build(BuildContext context) {
    // highlight top 4 teams in their glow colour (like Champions League spots)
    final isHighlighted = index < 4;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '${team.rank}',
              style: TextStyle(
                color: isHighlighted ? glowColor : Colors.white54,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // Logo
          if (team.logo.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: CachedNetworkImage(
                imageUrl: team.logo,
                width: 20,
                height: 20,
                errorWidget: (_, __, ___) => const Icon(Icons.sports_soccer, size: 20, color: Colors.white24),
              ),
            ),
          Expanded(
            child: Text(
              team.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          _DataCell('${team.played}'),
          _DataCell('${team.won}'),
          _DataCell('${team.drawn}'),
          _DataCell('${team.lost}'),
          _DataCell(team.goalDiff >= 0 ? '+${team.goalDiff}' : '${team.goalDiff}'),
          SizedBox(
            width: 30,
            child: Text(
              '${team.points}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DataCell extends StatelessWidget {
  final String text;
  const _DataCell(this.text);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 30,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white54, fontSize: 11),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bracket Tab
// ─────────────────────────────────────────────────────────────────────────────

class _BracketTab extends StatelessWidget {
  final bool loading;
  final String? error;
  final List<_BracketMatch> matches;
  final bool hasBracket;
  final Color glowColor;
  final VoidCallback onRetry;

  const _BracketTab({
    required this.loading,
    required this.error,
    required this.matches,
    required this.hasBracket,
    required this.glowColor,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(glowColor),
          strokeWidth: 2.5,
        ),
      );
    }

    if (error != null) {
      return _ErrorState(message: error!, onRetry: onRetry);
    }

    if (!hasBracket || matches.isEmpty) {
      return _EmptyState(
        icon: Icons.account_tree_outlined,
        message: 'No knockout rounds available yet.\nCheck back when the competition reaches Quarter-Finals.',
      );
    }

    // Group by round and sort in logical bracket order
    final Map<String, List<_BracketMatch>> byRound = {};
    for (final m in matches) {
      byRound.putIfAbsent(m.round, () => []).add(m);
    }
    final sortedRounds = byRound.keys.toList()
      ..sort((a, b) => _roundOrder(a).compareTo(_roundOrder(b)));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header banner
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: glowColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: glowColor.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.emoji_events_rounded, color: glowColor, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Tournament Bracket',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const Spacer(),
                Text(
                  'Scroll →',
                  style: TextStyle(color: Colors.white30, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // The visual bracket — horizontally scrollable
        Expanded(
          child: _BracketVisualization(
            byRound: byRound,
            sortedRounds: sortedRounds,
            glowColor: glowColor,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Visual Bracket Tree
// ─────────────────────────────────────────────────────────────────────────────

class _BracketVisualization extends StatelessWidget {
  final Map<String, List<_BracketMatch>> byRound;
  final List<String> sortedRounds;
  final Color glowColor;

  const _BracketVisualization({
    required this.byRound,
    required this.sortedRounds,
    required this.glowColor,
  });

  // Layout constants
  static const double _cardW = 152.0;
  static const double _cardH = 76.0;
  static const double _connW = 48.0;  // horizontal connector space between rounds
  static const double _pairGap = 14.0; // gap between the 2 matches in a bracket pair
  static const double _groupGap = 52.0; // gap between groups in the same round
  static const double _pad = 16.0;

  /// Compute y-positions for the first (widest) round.
  /// Pairs are separated by _pairGap; groups by _groupGap.
  static List<double> _round0Positions(int n) {
    if (n == 0) return [];
    final List<double> pos = [0.0];
    for (int i = 1; i < n; i++) {
      // gap before match i: within pair = pairGap (i-1 even), between pairs = groupGap (i-1 odd)
      final gap = (i - 1) % 2 == 0 ? _pairGap : _groupGap;
      pos.add(pos.last + _cardH + gap);
    }
    return pos;
  }

  /// Each match in the next round is centered between its pair in the current round.
  static List<double> _nextRoundPositions(List<double> prev) {
    final List<double> pos = [];
    for (int i = 0; i < prev.length; i += 2) {
      final y1 = prev[i] + _cardH / 2;
      final y2 = i + 1 < prev.length ? prev[i + 1] + _cardH / 2 : y1;
      pos.add((y1 + y2) / 2 - _cardH / 2);
    }
    return pos;
  }

  @override
  Widget build(BuildContext context) {
    // Compute y-positions for all rounds
    final List<List<double>> allYPos = [];
    List<double> current = _round0Positions(byRound[sortedRounds.first]!.length);
    allYPos.add(current);
    for (int ri = 1; ri < sortedRounds.length; ri++) {
      current = _nextRoundPositions(current);
      allYPos.add(current);
    }

    // Total canvas size
    final double totalW = _pad + sortedRounds.length * _cardW +
        (sortedRounds.length - 1) * _connW + _pad;
    final double totalH = _pad + (allYPos.first.isEmpty
        ? _cardH
        : allYPos.first.last + _cardH) + _pad + 80;

    // X left edge of each round
    final List<double> roundX = List.generate(
      sortedRounds.length,
      (i) => _pad + i * (_cardW + _connW),
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(bottom: 80),
      child: SingleChildScrollView(
        child: SizedBox(
          width: totalW,
          height: totalH,
          child: Stack(
            children: [
              // ── Bracket connector lines ──────────────────────────────────
              CustomPaint(
                size: Size(totalW, totalH),
                painter: _BracketLinePainter(
                  allYPos: allYPos,
                  roundX: roundX,
                  cardW: _cardW,
                  cardH: _cardH,
                  connW: _connW,
                  glowColor: glowColor,
                ),
              ),

              // ── Round labels ─────────────────────────────────────────────
              for (int ri = 0; ri < sortedRounds.length; ri++)
                Positioned(
                  left: roundX[ri],
                  top: 0,
                  width: _cardW,
                  child: _RoundLabel(
                    round: sortedRounds[ri],
                    glowColor: glowColor,
                  ),
                ),

              // ── Match cards ──────────────────────────────────────────────
              for (int ri = 0; ri < sortedRounds.length; ri++)
                for (int mi = 0;
                    mi < byRound[sortedRounds[ri]]!.length;
                    mi++)
                  Positioned(
                    left: roundX[ri],
                    top: 24 + allYPos[ri][mi], // 24 = label height
                    width: _cardW,
                    height: _cardH,
                    child: _BracketCard(
                      match: byRound[sortedRounds[ri]]![mi],
                      glowColor: glowColor,
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Round label chip
// ─────────────────────────────────────────────────────────────────────────────

class _RoundLabel extends StatelessWidget {
  final String round;
  final Color glowColor;

  const _RoundLabel({required this.round, required this.glowColor});

  String _label(String r) {
    final l = r.toLowerCase();
    if (l.contains('quarter')) return 'QUARTER-FINALS';
    if (l.contains('semi')) return 'SEMI-FINALS';
    if (l.contains('3rd') || l.contains('third')) return '3RD PLACE';
    if (l.contains('final')) return 'FINAL';
    return r.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: Center(
        child: Text(
          _label(round),
          style: TextStyle(
            color: glowColor,
            fontSize: 9,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CustomPainter for bracket connector lines
// ─────────────────────────────────────────────────────────────────────────────

class _BracketLinePainter extends CustomPainter {
  final List<List<double>> allYPos;
  final List<double> roundX;
  final double cardW, cardH, connW;
  final Color glowColor;

  const _BracketLinePainter({
    required this.allYPos,
    required this.roundX,
    required this.cardW,
    required this.cardH,
    required this.connW,
    required this.glowColor,
  });

  static const double _labelOffset = 24.0; // matches the "top: 24 +" in card positions

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = glowColor.withValues(alpha: 0.45)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (int ri = 0; ri < allYPos.length - 1; ri++) {
      final prevPositions = allYPos[ri];
      final nextPositions = allYPos[ri + 1];

      final double leftX = roundX[ri] + cardW;       // right edge of left-round cards
      final double rightX = roundX[ri + 1];           // left edge of right-round cards
      final double midX = (leftX + rightX) / 2;

      for (int ni = 0; ni < nextPositions.length; ni++) {
        final int src1 = ni * 2;
        final int src2 = ni * 2 + 1;

        final double nextCenterY = _labelOffset + nextPositions[ni] + cardH / 2;

        if (src1 < prevPositions.length) {
          final double y1 = _labelOffset + prevPositions[src1] + cardH / 2;

          // Horizontal line from card 1 right edge to midX
          canvas.drawLine(Offset(leftX, y1), Offset(midX, y1), linePaint);

          if (src2 < prevPositions.length) {
            final double y2 = _labelOffset + prevPositions[src2] + cardH / 2;

            // Horizontal line from card 2 right edge to midX
            canvas.drawLine(Offset(leftX, y2), Offset(midX, y2), linePaint);

            // Vertical line connecting the two at midX
            canvas.drawLine(Offset(midX, y1), Offset(midX, y2), linePaint);
          }

          // Horizontal line from midX to next round card left edge
          canvas.drawLine(Offset(midX, nextCenterY), Offset(rightX, nextCenterY), linePaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_BracketLinePainter old) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Compact match card used inside the bracket tree
// ─────────────────────────────────────────────────────────────────────────────

class _BracketCard extends StatelessWidget {
  final _BracketMatch match;
  final Color glowColor;

  const _BracketCard({required this.match, required this.glowColor});

  bool get _done => match.homeScore != null && match.awayScore != null;

  @override
  Widget build(BuildContext context) {
    final homeWon = _done && match.homeScore! > match.awayScore!;
    final awayWon = _done && match.awayScore! > match.homeScore!;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0D1B2A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: _done
              ? glowColor.withValues(alpha: 0.5)
              : Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: _done
            ? [
                BoxShadow(
                  color: glowColor.withValues(alpha: 0.18),
                  blurRadius: 10,
                )
              ]
            : [],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _BracketTeamRow(
            logo: match.homeLogo,
            name: match.homeTeam,
            score: match.homeScore,
            isWinner: homeWon,
            glowColor: glowColor,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Divider(
              color: Colors.white.withValues(alpha: 0.06),
              height: 1,
            ),
          ),
          _BracketTeamRow(
            logo: match.awayLogo,
            name: match.awayTeam,
            score: match.awayScore,
            isWinner: awayWon,
            glowColor: glowColor,
          ),
        ],
      ),
    );
  }
}

class _BracketTeamRow extends StatelessWidget {
  final String? logo;
  final String name;
  final int? score;
  final bool isWinner;
  final Color glowColor;

  const _BracketTeamRow({
    required this.logo,
    required this.name,
    required this.score,
    required this.isWinner,
    required this.glowColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Row(
        children: [
          // Logo
          if (logo != null && logo!.isNotEmpty)
            CachedNetworkImage(
              imageUrl: logo!,
              width: 18,
              height: 18,
              errorWidget: (_, __, ___) => const Icon(
                Icons.sports_soccer,
                size: 14,
                color: Colors.white24,
              ),
            )
          else
            const SizedBox(
              width: 18,
              height: 18,
              child: Icon(Icons.sports_soccer, size: 14, color: Colors.white24),
            ),
          const SizedBox(width: 6),
          // Team name
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isWinner ? Colors.white : Colors.white60,
                fontSize: 11,
                fontWeight: isWinner ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          // Score
          if (score != null)
            Container(
              width: 22,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: 2),
              decoration: BoxDecoration(
                color: isWinner
                    ? glowColor.withValues(alpha: 0.25)
                    : Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '$score',
                style: TextStyle(
                  color: isWinner ? glowColor : Colors.white54,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            )
          else
            Container(
              width: 22,
              height: 20,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                '-',
                style: TextStyle(color: Colors.white24, fontSize: 11),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared utility widgets
// ─────────────────────────────────────────────────────────────────────────────

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off_rounded, color: Colors.white24, size: 52),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(color: Colors.white38),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.brandBlue,
                side: const BorderSide(color: AppColors.brandBlue),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 56, color: Colors.white12),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(color: Colors.white30),
            ),
          ],
        ),
      ),
    );
  }
}

