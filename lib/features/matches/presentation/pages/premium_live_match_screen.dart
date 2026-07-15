import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_radius.dart';
import '../../data/datasources/matches_datasource.dart';

class PremiumLiveMatchScreen extends ConsumerStatefulWidget {
  final String? matchWidgetHtml;
  final String? matchStreamUrl;
  final String matchTitle;
  final String? matchId;

  const PremiumLiveMatchScreen({
    super.key,
    this.matchWidgetHtml,
    this.matchStreamUrl,
    required this.matchTitle,
    this.matchId,
  });

  @override
  ConsumerState<PremiumLiveMatchScreen> createState() => _PremiumLiveMatchScreenState();
}

class _PremiumLiveMatchScreenState extends ConsumerState<PremiumLiveMatchScreen> {
  InAppWebViewController? webViewController;
  bool isLoading = true;
  Timer? _refreshTimer;
  String? _currentStreamUrl;

  @override
  void initState() {
    super.initState();
    _currentStreamUrl = widget.matchStreamUrl;

    // Fallback: Ensure the loading indicator is dismissed after 3 seconds,
    // so it doesn't get stuck indefinitely if background resources take too long to load.
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && isLoading) {
        setState(() {
          isLoading = false;
        });
      }
    });

    if (widget.matchId != null) {
      _startRefreshTimer();
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _startRefreshTimer() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      try {
        final matchesDatasource = ref.read(matchesDatasourceProvider);
        final result = await matchesDatasource.watchMatch(widget.matchId!);
        
        if (result.status == 'available' && result.streamUrl != null && result.streamUrl!.isNotEmpty) {
          final newStreamUrl = result.streamUrl!;
          if (newStreamUrl != _currentStreamUrl) {
            if (mounted) {
              setState(() {
                _currentStreamUrl = newStreamUrl;
                isLoading = true; // Show loader during the reload of the new URL
              });

              // Reset safety timer for the new URL load
              Future.delayed(const Duration(seconds: 3), () {
                if (mounted && isLoading) {
                  setState(() {
                    isLoading = false;
                  });
                }
              });

              _loadStream(newStreamUrl);
            }
          }
        }
      } catch (e) {
        debugPrint("[PremiumLiveMatchScreen Refresh Timer] Error: $e");
      }
    });
  }

  String? _extractYoutubeVideoId(String url) {
    final regExps = [
      RegExp(r'youtu\.be\/([a-zA-Z0-9_-]{11})'),
      RegExp(r'youtube\.com\/watch\?v=([a-zA-Z0-9_-]{11})'),
      RegExp(r'youtube\.com\/embed\/([a-zA-Z0-9_-]{11})'),
      RegExp(r'youtube\.com\/v\/([a-zA-Z0-9_-]{11})'),
      RegExp(r'youtube\.com\/live\/([a-zA-Z0-9_-]{11})'),
      RegExp(r'youtube\.com\/shorts\/([a-zA-Z0-9_-]{11})'),
    ];

    for (final regExp in regExps) {
      final match = regExp.firstMatch(url);
      if (match != null && match.groupCount >= 1) {
        return match.group(1);
      }
    }

    try {
      final uri = Uri.tryParse(url);
      if (uri != null) {
        if (uri.host.contains('youtube.com') && uri.queryParameters.containsKey('v')) {
          return uri.queryParameters['v'];
        }
      }
    } catch (_) {}

    return null;
  }

  static const String _youtubeStyles = '''
    /* Hide headers, footers, suggestions, comments, recommendations and open app promotions */
    ytm-header-bar,
    .ytm-header-bar,
    #header-bar,
    ytm-pivot-bar-renderer,
    .ytm-pivot-bar-renderer,
    ytm-single-column-watch-next-results-renderer,
    #related,
    ytm-media-metadata-renderer,
    ytm-comment-section-renderer,
    .ytm-comment-section-renderer,
    ytm-promoted-sparkles-web-renderer,
    ytm-open-app-receiver,
    .player-buttons-container,
    .top-bar-actions,
    #playlist,
    .watch-queue-wrapper,
    #ad-carousel,
    .ad-container,
    .ytp-share-button,
    .ytp-copylink-button,
    .open-app-button,
    .mobile-app-banner {
      display: none !important;
      opacity: 0 !important;
      height: 0 !important;
      width: 0 !important;
      pointer-events: none !important;
    }

    body, html {
      background-color: #000 !important;
      margin: 0 !important;
      padding: 0 !important;
      overflow: hidden !important;
      width: 100% !important;
      height: 100% !important;
    }

    /* Force the video player to fit 100% of the screen space */
    #player-container-id,
    .player-container,
    #player,
    .video-player,
    .html5-video-player,
    .html5-video-container,
    video {
      position: fixed !important;
      top: 0 !important;
      left: 0 !important;
      width: 100% !important;
      height: 100% !important;
      max-width: 100% !important;
      max-height: 100% !important;
      margin: 0 !important;
      padding: 0 !important;
      z-index: 99999 !important;
      background-color: #000 !important;
    }
  ''';

  static const String _youtubeJsScript = '''
    (function() {
      var cleanInterval = setInterval(function() {
        var selectorsToHide = [
          'ytm-header-bar',
          'ytm-pivot-bar-renderer',
          'ytm-single-column-watch-next-results-renderer',
          '#related',
          'ytm-media-metadata-renderer',
          'ytm-comment-section-renderer',
          'ytm-promoted-sparkles-web-renderer',
          'ytm-open-app-receiver',
          '.player-buttons-container',
          '.top-bar-actions',
          '#playlist',
          '.watch-queue-wrapper',
          '#ad-carousel',
          '.ad-container',
          '.ytp-share-button',
          '.ytp-copylink-button',
          '.open-app-button',
          '.mobile-app-banner',
          'ytm-item-section-renderer',
          'ytm-watch-metadata',
          'ytm-engagement-panel-section-list-renderer',
          '.ytm-item-section-renderer'
        ];

        selectorsToHide.forEach(function(selector) {
          document.querySelectorAll(selector).forEach(function(el) {
            el.style.setProperty('display', 'none', 'important');
            el.style.setProperty('height', '0px', 'important');
            el.style.setProperty('opacity', '0', 'important');
            el.style.setProperty('pointer-events', 'none', 'important');
          });
        });

        document.body.style.setProperty('background-color', '#000', 'important');
        document.body.style.setProperty('margin', '0', 'important');
        document.body.style.setProperty('padding', '0', 'important');
        document.body.style.setProperty('overflow', 'hidden', 'important');
        document.body.style.setProperty('width', '100vw', 'important');
        document.body.style.setProperty('height', '100vh', 'important');

        var playerSelectors = [
          '#player-container-id',
          '.player-container',
          '#player',
          '.video-player',
          '.html5-video-player',
          '.html5-video-container',
          'video'
        ];

        playerSelectors.forEach(function(selector) {
          document.querySelectorAll(selector).forEach(function(el) {
            el.style.setProperty('position', 'fixed', 'important');
            el.style.setProperty('top', '0', 'important');
            el.style.setProperty('left', '0', 'important');
            el.style.setProperty('width', '100vw', 'important');
            el.style.setProperty('height', '100vh', 'important');
            el.style.setProperty('max-width', '100vw', 'important');
            el.style.setProperty('max-height', '100vh', 'important');
            el.style.setProperty('z-index', '99999', 'important');
            el.style.setProperty('background-color', '#000', 'important');
          });
        });
      }, 100);

      setTimeout(function() {
        clearInterval(cleanInterval);
      }, 15000);
    })();
  ''';

  void _loadStream(String streamUrl) {
    if (webViewController == null) return;

    final videoId = _extractYoutubeVideoId(streamUrl);
    if (videoId != null) {
      // Use YouTube's mobile watch page directly to bypass the Error 152-4 iframe embed blocking.
      // We will inject CSS to hide everything else and only render the video player.
      webViewController!.loadUrl(
        urlRequest: URLRequest(
          url: WebUri('https://m.youtube.com/watch?v=$videoId'),
        ),
      );
      return;
    }

    // Convert standard Kick stream page URLs to player-only embed URLs
    String targetUrl = streamUrl;
    try {
      final uri = Uri.tryParse(streamUrl);
      if (uri != null && uri.host.contains('kick.com')) {
        if (!uri.host.startsWith('player.')) {
          final segments = uri.pathSegments;
          if (segments.isNotEmpty && segments.length == 1) {
            final channelName = segments.first;
            final staticPaths = {'search', 'categories', 'login', 'signup', 'about', 'help', 'terms', 'privacy'};
            if (!staticPaths.contains(channelName.toLowerCase())) {
              targetUrl = 'https://player.kick.com/$channelName';
            }
          }
        }
      }
    } catch (_) {}

    // Load the final resolved stream URL
    webViewController!.loadUrl(
      urlRequest: URLRequest(
        url: WebUri(targetUrl),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final hasWidget = widget.matchWidgetHtml != null && widget.matchWidgetHtml!.isNotEmpty;
    final hasStream = _currentStreamUrl != null && _currentStreamUrl!.isNotEmpty;
    final hasContent = hasWidget || hasStream;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.matchTitle),
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      ),
      body: hasContent
          ? Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: AppRadius.lgAll,
                border: Border.all(color: borderColor),
              ),
              child: ClipRRect(
                borderRadius: AppRadius.lgAll,
                child: Stack(
                  children: [
                    InAppWebView(
                      initialSettings: InAppWebViewSettings(
                        javaScriptEnabled: true,
                        allowsInlineMediaPlayback: true,
                        supportZoom: false,
                        verticalScrollBarEnabled: false,
                        horizontalScrollBarEnabled: false,
                        domStorageEnabled: true,
                        useWideViewPort: true,
                        loadWithOverviewMode: true,
                        mediaPlaybackRequiresUserGesture: false,
                      ),
                      onWebViewCreated: (controller) {
                        webViewController = controller;
                        if (hasWidget) {
                          controller.loadData(
                            data: widget.matchWidgetHtml!,
                            mimeType: 'text/html',
                            encoding: 'utf-8',
                            baseUrl: WebUri('https://api-sports.io'),
                          );
                        } else if (hasStream) {
                          _loadStream(_currentStreamUrl!);
                        }
                      },
                      onLoadStart: (controller, url) {
                        if (_currentStreamUrl?.contains('youtube') == true) {
                          controller.injectCSSCode(source: _youtubeStyles);
                          controller.evaluateJavascript(source: _youtubeJsScript);
                        }
                      },
                      onProgressChanged: (controller, progress) {
                        if (progress >= 70) {
                          setState(() {
                            isLoading = false;
                          });
                        }
                        if (_currentStreamUrl?.contains('youtube') == true) {
                          controller.injectCSSCode(source: _youtubeStyles);
                          controller.evaluateJavascript(source: _youtubeJsScript);
                        }
                      },
                      onConsoleMessage: (controller, consoleMessage) {
                        debugPrint("[WebView JS Console] ${consoleMessage.message}");
                      },
                      onLoadStop: (controller, url) {
                        setState(() {
                          isLoading = false;
                        });
                        if (_currentStreamUrl?.contains('youtube') == true) {
                          controller.injectCSSCode(source: _youtubeStyles);
                          controller.evaluateJavascript(source: _youtubeJsScript);
                          controller.evaluateJavascript(source: "document.querySelector('video')?.play();");
                        }
                      },
                    ),
                    if (isLoading)
                      const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.brandBlue,
                        ),
                      ),
                  ],
                ),
              ),
            )
          : Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.analytics_outlined,
                      size: 48,
                      color: AppColors.brandBlue,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Live Tracker Loading',
                      style: AppTextStyles.titleLarge.copyWith(color: textPrimary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Detailed 2D match statistics and tracker updates will appear here once active.',
                      style: AppTextStyles.bodySmall.copyWith(color: textSecondary),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
