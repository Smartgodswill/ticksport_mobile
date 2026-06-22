import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_radius.dart';

class PremiumLiveMatchScreen extends StatefulWidget {
  final String? matchWidgetHtml;
  final String matchTitle;

  const PremiumLiveMatchScreen({
    super.key,
    this.matchWidgetHtml,
    required this.matchTitle,
  });

  @override
  State<PremiumLiveMatchScreen> createState() => _PremiumLiveMatchScreenState();
}

class _PremiumLiveMatchScreenState extends State<PremiumLiveMatchScreen> {
  InAppWebViewController? webViewController;
  bool isLoading = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final hasWidget = widget.matchWidgetHtml != null && widget.matchWidgetHtml!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.matchTitle),
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      ),
      body: hasWidget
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
                      ),
                      onWebViewCreated: (controller) {
                        webViewController = controller;
                        if (widget.matchWidgetHtml != null) {
                          controller.loadData(
                            data: widget.matchWidgetHtml!,
                            mimeType: 'text/html',
                            encoding: 'utf-8',
                            baseUrl: WebUri('https://api-sports.io'), // Use default base URL for local assets/scripts if needed
                          );
                        }
                      },
                      onProgressChanged: (controller, progress) {
                        if (progress >= 90) {
                          setState(() {
                            isLoading = false;
                          });
                        }
                      },
                      onConsoleMessage: (controller, consoleMessage) {
                        debugPrint("[WebView JS Console] ${consoleMessage.message}");
                      },
                      onLoadStop: (controller, url) {
                        setState(() {
                          isLoading = false;
                        });
                      },
                    ),
                    if (isLoading)
                      const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.brandGreen,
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
                      color: AppColors.brandGreen,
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
