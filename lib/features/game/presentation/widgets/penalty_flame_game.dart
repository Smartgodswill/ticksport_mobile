import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

/// ════════════════════════════════════════════════════════════════════════════
/// DLS-STYLE PENALTY SHOOTOUT — FLAME 2D GAME ENGINE
/// ════════════════════════════════════════════════════════════════════════════
///
/// Architecture (5 independent layers, bottom to top):
///   Layer 1: Stadium background (goal_post_stadium.png)
///   Layer 2: Goalkeeper (sprite swap: standing → dive_left / dive_right)
///   Layer 3: Striker    (sprite swap: standing → kick)
///   Layer 4: Soccer ball (independent physics: parabolic arc + spin + depth)
///   Layer 5: (Result badge handled by Flutter widget layer above)
///
/// Pixel-Perfect Goal Post Boundaries (measured from goal_post_stadium.png):
///   Left  Post X: 0.16   Right Post X: 0.84
///   Crossbar   Y: 0.38   Goal Line  Y: 0.55
///
/// All goalkeeper movement and ball targets are HARD-CLAMPED inside these
/// boundaries. The keeper can NEVER leave the goal frame.
/// ════════════════════════════════════════════════════════════════════════════

class PenaltyFlameGame extends FlameGame {
  // ── Sprite Components (live on-screen objects) ─────────────────────────────
  late SpriteComponent stadiumBg;
  late SpriteComponent goalkeeperComponent;
  late SpriteComponent strikerComponent;
  late SpriteComponent ballComponent;

  // ── Pre-loaded Sprite Variants for Instant Swap ────────────────────────────
  late Sprite _gkStandingSprite;
  late Sprite _gkDiveLeftSprite;
  late Sprite _gkDiveRightSprite;
  late Sprite _strikerStandingSprite;
  late Sprite _strikerKickSprite;
  late Sprite _ballSprite;

  // ── Game Configuration ─────────────────────────────────────────────────────
  final String roundType; // 'DEFEND' or 'STRIKE'
  final Function(String direction) onDirectionChosen;

  bool isAnimating = false;
  String? currentDirection;
  bool? isGoalResult;

  // ══════════════════════════════════════════════════════════════════════════
  // PIXEL-PERFECT GOAL POST CONSTANTS (from image pixel scan)
  // ══════════════════════════════════════════════════════════════════════════
  //
  //  These are percentages of the game canvas (0.0 to 1.0).
  //  Measured by scanning white pixels in goal_post_stadium.png (1024×1024).
  //
  static const double _leftPostX  = 0.16;  // Left  goalpost X boundary
  static const double _rightPostX = 0.84;  // Right goalpost X boundary
  // Crossbar Y: 0.38, Goal Line Y: 0.55, Net Center Y: 0.46
  // (used for alignment calculations in comments above)

  // Goalkeeper positions (all INSIDE the goal frame)
  static const double _gkStandX     = 0.50;  // Center of goal
  static const double _gkStandY     = 0.55;  // ON the goal line (feet touching line)
  static const double _gkDiveLeftX  = 0.26;  // Inside left post (0.16 + 0.10 padding)
  static const double _gkDiveRightX = 0.74;  // Inside right post (0.84 - 0.10 padding)
  static const double _gkDiveY      = 0.52;  // Slightly above goal line (mid-air dive)
  static const double _gkCenterY    = 0.49;  // Jump upward for center save

  // Ball positions
  static const double _ballSpotX = 0.50;  // Penalty spot X (center)
  static const double _ballSpotY = 0.80;  // Penalty spot Y

  // Ball target zones (INSIDE the net frame)
  static const double _ballTargetLeftX   = 0.26;  // Inside left post
  static const double _ballTargetRightX  = 0.74;  // Inside right post
  static const double _ballTargetCenterX = 0.50;  // Dead center
  static const double _ballTargetLeftY   = 0.42;  // Below crossbar
  static const double _ballTargetRightY  = 0.42;  // Below crossbar
  static const double _ballTargetCenterY = 0.40;  // Just below crossbar

  // Striker positions
  static const double _strikerStandX = 0.50;
  static const double _strikerStandY = 0.88;
  static const double _strikerRunUpY = 0.75;  // Forward lunge target

  // ══════════════════════════════════════════════════════════════════════════
  // ANIMATION STATE
  // ══════════════════════════════════════════════════════════════════════════
  bool _animRunning = false;
  double _animTime = 0.0;

  // Animation timeline durations (seconds)
  static const double _kickDelay      = 0.15;  // 150ms before ball launches
  static const double _ballFlightTime = 0.40;  // 400ms ball flight
  // Total animation is ~0.60s (_kickDelay + _ballFlightTime)

  // Interpolation source & target vectors
  Vector2 _ballStart  = Vector2.zero();
  Vector2 _ballTarget = Vector2.zero();
  Vector2 _gkStart    = Vector2.zero();
  Vector2 _gkTarget   = Vector2.zero();

  bool _ballShouldVanish = false;
  bool _gkDoveLeft = false;
  bool _gkDoveRight = false;
  bool _strikerKicked = false;

  PenaltyFlameGame({
    required this.roundType,
    required this.onDirectionChosen,
  });

  @override
  Color backgroundColor() => const Color(0xFF040812);

  // ════════════════════════════════════════════════════════════════════════════
  // ASSET LOADING
  // ════════════════════════════════════════════════════════════════════════════
  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // ── Pre-load ALL 6 sprite variants for instant swap ───────────────────
    _gkStandingSprite    = await Sprite.load('png/gk_standing.png');
    _gkDiveLeftSprite    = await Sprite.load('png/gk_dive_left.png');
    _gkDiveRightSprite   = await Sprite.load('png/gk_dive_right.png');
    _strikerStandingSprite = await Sprite.load('png/striker_standing.png');
    _strikerKickSprite   = await Sprite.load('png/striker_kick.png');
    _ballSprite          = await Sprite.load('png/soccer_ball.png');

    // ── Layer 1: Stadium Goal Post Background ────────────────────────────
    final bgSprite = await Sprite.load('png/goal_post_stadium.png');
    stadiumBg = SpriteComponent(
      sprite: bgSprite,
      size: size,
      position: Vector2.zero(),
    );
    add(stadiumBg);

    // ── Layer 2: Goalkeeper — crouched ready stance on goal line ──────────
    final gkWidth  = size.x * 0.22;
    final gkHeight = size.x * 0.22;
    goalkeeperComponent = SpriteComponent(
      sprite: _gkStandingSprite,
      size: Vector2(gkWidth, gkHeight),
      anchor: Anchor.center,
      position: Vector2(size.x * _gkStandX, size.y * _gkStandY),
    );
    add(goalkeeperComponent);

    // ── Layer 3: Striker — standing behind penalty spot ───────────────────
    final strikerWidth  = size.x * 0.24;
    final strikerHeight = size.x * 0.24;
    strikerComponent = SpriteComponent(
      sprite: _strikerStandingSprite,
      size: Vector2(strikerWidth, strikerHeight),
      anchor: Anchor.center,
      position: Vector2(size.x * _strikerStandX, size.y * _strikerStandY),
    );
    if (roundType == 'STRIKE') {
      add(strikerComponent);
    }

    // ── Layer 4: Soccer Ball — separate physics object at penalty spot ───
    final ballDiameter = size.x * 0.065;
    ballComponent = SpriteComponent(
      sprite: _ballSprite,
      size: Vector2(ballDiameter, ballDiameter),
      anchor: Anchor.center,
      position: Vector2(size.x * _ballSpotX, size.y * _ballSpotY),
    );
    add(ballComponent);
  }

  // ════════════════════════════════════════════════════════════════════════════
  // 60 FPS GAME LOOP — Frame-by-frame physics interpolation
  // ════════════════════════════════════════════════════════════════════════════
  @override
  void update(double dt) {
    super.update(dt);
    if (!_animRunning) return;

    _animTime += dt;

    // ── Phase 1: Striker Run-Up (0 → _kickDelay) ─────────────────────────
    if (roundType == 'STRIKE' && _animTime < _kickDelay) {
      final runT = (_animTime / _kickDelay).clamp(0.0, 1.0);
      final easedRun = _easeOutCubic(runT);

      // Striker slides forward toward the ball
      strikerComponent.position = Vector2(
        size.x * _strikerStandX,
        size.y * _strikerStandY + (size.y * _strikerRunUpY - size.y * _strikerStandY) * easedRun,
      );

      // Swap to kick pose at 60% through run-up
      if (runT > 0.6 && !_strikerKicked) {
        _strikerKicked = true;
        strikerComponent.sprite = _strikerKickSprite;
        // Slight scale up for impact emphasis
        strikerComponent.scale = Vector2.all(1.08);
      }

      return; // Don't start ball/keeper until run-up completes
    }

    // ── Phase 2: Ball Flight + Goalkeeper Dive (_kickDelay → _totalAnimTime) ─
    final flightTime = _animTime - _kickDelay;
    final t = (flightTime / _ballFlightTime).clamp(0.0, 1.0);
    final easedBall = _easeOutCubic(t);
    final easedGk   = _easeOutBack(t);

    // ── Ball Physics: Parabolic arc + depth scaling + spin ────────────────
    final ballX = _ballStart.x + (_ballTarget.x - _ballStart.x) * easedBall;

    // Parabolic arc: ball rises then dips into the goal
    final arcHeight = size.y * 0.07;
    final ballY = _ballStart.y + (_ballTarget.y - _ballStart.y) * easedBall
        - math.sin(easedBall * math.pi) * arcHeight;

    ballComponent.position = Vector2(ballX, ballY);

    // Perspective depth scaling: 1.0 → 0.35 as ball goes "into" the goal
    final depthScale = 1.0 - (easedBall * 0.65);
    ballComponent.scale = Vector2.all(depthScale.clamp(0.30, 1.0));

    // Ball spin rotation (1.5 full rotations during flight)
    ballComponent.angle = easedBall * math.pi * 3.0;

    // Ball vanishes into the net on a goal scored
    if (_ballShouldVanish && easedBall > 0.88) {
      ballComponent.scale = Vector2.all(0.0); // Gone into the net
    }

    // ── Goalkeeper Dive: Athletic slide inside goal posts ─────────────────
    final gkX = _gkStart.x + (_gkTarget.x - _gkStart.x) * easedGk;
    final gkY = _gkStart.y + (_gkTarget.y - _gkStart.y) * easedGk;

    // HARD CLAMP: goalkeeper X must ALWAYS stay inside the posts
    final clampedGkX = gkX.clamp(
      size.x * (_leftPostX + 0.06),  // Never touch left post
      size.x * (_rightPostX - 0.06), // Never touch right post
    );
    goalkeeperComponent.position = Vector2(clampedGkX, gkY);

    // Swap goalkeeper sprite mid-dive (at 20% progress for snappy feel)
    if (easedGk > 0.15) {
      if (_gkDoveLeft) {
        goalkeeperComponent.sprite = _gkDiveLeftSprite;
      } else if (_gkDoveRight) {
        goalkeeperComponent.sprite = _gkDiveRightSprite;
      }
    }

    // ── Animation Complete ────────────────────────────────────────────────
    if (t >= 1.0) {
      _animRunning = false;
      isAnimating = false;
    }
  }

  // ════════════════════════════════════════════════════════════════════════════
  // EASING FUNCTIONS (DLS-style motion)
  // ════════════════════════════════════════════════════════════════════════════

  /// Smooth deceleration — ball slows as it enters the net
  double _easeOutCubic(double t) {
    return 1.0 - math.pow(1.0 - t, 3).toDouble();
  }

  /// Overshoot bounce — goalkeeper snaps into dive position (athletic feel)
  double _easeOutBack(double t) {
    const c1 = 1.70158;
    const c3 = c1 + 1.0;
    return 1.0 + c3 * math.pow(t - 1, 3) + c1 * math.pow(t - 1, 2);
  }

  // ════════════════════════════════════════════════════════════════════════════
  // TRIGGER SHOT ANIMATION
  // Called by the Flutter widget layer after user picks direction
  // ════════════════════════════════════════════════════════════════════════════
  void triggerShotAnimation({
    required String direction,
    required String aiDirection,
    required bool isGoal,
  }) {
    isAnimating = true;
    currentDirection = direction;
    isGoalResult = isGoal;
    _animTime = 0.0;
    _strikerKicked = false;

    // ── Calculate ball target (always INSIDE the net frame) ───────────────
    final shotDir = roundType == 'DEFEND' ? aiDirection : direction;
    double targetX, targetY;
    if (shotDir == 'LEFT') {
      targetX = size.x * _ballTargetLeftX;
      targetY = size.y * _ballTargetLeftY;
    } else if (shotDir == 'RIGHT') {
      targetX = size.x * _ballTargetRightX;
      targetY = size.y * _ballTargetRightY;
    } else {
      targetX = size.x * _ballTargetCenterX;
      targetY = size.y * _ballTargetCenterY;
    }

    // ── Calculate goalkeeper dive target (CLAMPED inside posts) ───────────
    final gkDir = roundType == 'DEFEND' ? direction : aiDirection;
    double gkTargetX, gkTargetY;
    _gkDoveLeft = false;
    _gkDoveRight = false;

    if (gkDir == 'LEFT') {
      gkTargetX = size.x * _gkDiveLeftX;
      gkTargetY = size.y * _gkDiveY;
      _gkDoveLeft = true;
    } else if (gkDir == 'RIGHT') {
      gkTargetX = size.x * _gkDiveRightX;
      gkTargetY = size.y * _gkDiveY;
      _gkDoveRight = true;
    } else {
      gkTargetX = size.x * _gkStandX;
      gkTargetY = size.y * _gkCenterY;
    }

    // ── Store animation state ────────────────────────────────────────────
    _ballStart  = Vector2(size.x * _ballSpotX, size.y * _ballSpotY);
    _ballTarget = Vector2(targetX, targetY);
    _gkStart    = Vector2(size.x * _gkStandX, size.y * _gkStandY);
    _gkTarget   = Vector2(gkTargetX, gkTargetY);
    _ballShouldVanish = isGoal;
    _animRunning = true;

    // If not STRIKE round, skip striker run-up
    if (roundType != 'STRIKE') {
      _animTime = _kickDelay; // Jump straight to ball flight
    }
  }

  // ════════════════════════════════════════════════════════════════════════════
  // RESET — Return everything to idle state for next round
  // ════════════════════════════════════════════════════════════════════════════
  void resetPositions() {
    _animRunning = false;
    isAnimating = false;
    currentDirection = null;
    isGoalResult = null;
    _animTime = 0.0;
    _strikerKicked = false;
    _gkDoveLeft = false;
    _gkDoveRight = false;

    // Goalkeeper → standing pose, centered on goal line
    goalkeeperComponent.sprite = _gkStandingSprite;
    goalkeeperComponent.position = Vector2(size.x * _gkStandX, size.y * _gkStandY);
    goalkeeperComponent.angle = 0.0;
    goalkeeperComponent.scale = Vector2.all(1.0);

    // Striker → standing pose, behind penalty spot
    strikerComponent.sprite = _strikerStandingSprite;
    strikerComponent.position = Vector2(size.x * _strikerStandX, size.y * _strikerStandY);
    strikerComponent.scale = Vector2.all(1.0);

    // Ball → penalty spot, full size, no rotation
    ballComponent.position = Vector2(size.x * _ballSpotX, size.y * _ballSpotY);
    ballComponent.scale = Vector2.all(1.0);
    ballComponent.angle = 0.0;
  }
}
