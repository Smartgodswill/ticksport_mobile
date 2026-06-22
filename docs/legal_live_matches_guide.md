# Legal Live Matches & Broadcasting Integration Guide

This reference document outlines how to legally integrate live football match content (broadcast schedules, deep links, and interactive visual centers) inside the **TickSport** Flutter application without violating copyright policies or risking App Store/Play Store rejection.

---

## 1. Architectural Overview & The Legal Matrix

Streaming premium matches (e.g., Premier League, UEFA Champions League) requires multi-million dollar broadcasting contracts. Attempting to scrape or embed illegal feeds will result in automatic bans from the Apple App Store and Google Play Store, alongside potential civil liability.

To provide live match experiences legally, you have two primary options:

| Strategy | User Experience | Implementation | Legal Basis |
| :--- | :--- | :--- | :--- |
| **TV Station & Deep Link API** | User views which channels/platforms are showing the match in their region and clicks to open the official broadcaster's platform (web or app). | Fetch broadcaster data per fixture via Sportmonks or API-Football. Map broadcaster IDs to official deep links/app schemes. | Fully legal directory. Broadcasters welcome traffic redirects. |
| **Live 2D Match Center Widgets** | User interacts with a real-time, animated 2D soccer field showing ball position, attacks, goals, and live statistics. | Embed official JS widgets from API-SPORTS or TheSports inside an `InAppWebView`. | Data APIs and widgets are licensed commercially. |

---

## 2. Option 1: TV Stations & Deep Link Routing

### A. Sportmonks TV Stations API Payload (v3)
By calling a fixture endpoint and including `tvStations`, Sportmonks returns the broadcasters licensed to show that match.

**Endpoint:**
```http
GET https://api.sportmonks.com/v3/football/fixtures/{fixture_id}?include=tvStations.country&api_token=YOUR_API_TOKEN
```

**JSON Response Payload Structure:**
```json
{
  "data": {
    "id": 18524312,
    "sport_id": 1,
    "league_id": 8,
    "season_id": 21646,
    "stage_id": 77453255,
    "group_id": null,
    "aggregate_id": null,
    "name": "Arsenal vs Chelsea",
    "starting_at": "2026-06-10 19:45:00",
    "result_info": null,
    "starting_at_timestamp": 1781207100,
    "tvstations": [
      {
        "id": 124,
        "name": "Sky Sports Main Event",
        "url": "https://www.skysports.com",
        "image_path": "https://cdn.sportmonks.com/images/soccer/tv-stations/124.png",
        "type": "tv",
        "related": {
          "country": {
            "id": 462,
            "name": "United Kingdom",
            "image_path": "https://cdn.sportmonks.com/images/countries/png/short/gb.png",
            "extra": {
              "iso2": "GB",
              "iso3": "GBR",
              "latitude": "55.378051",
              "longitude": "-3.435973"
            }
          }
        }
      },
      {
        "id": 89,
        "name": "Paramount+",
        "url": "https://www.paramountplus.com",
        "image_path": "https://cdn.sportmonks.com/images/soccer/tv-stations/89.png",
        "type": "stream",
        "related": {
          "country": {
            "id": 2,
            "name": "United States",
            "image_path": "https://cdn.sportmonks.com/images/countries/png/short/us.png",
            "extra": {
              "iso2": "US",
              "iso3": "USA",
              "latitude": "37.09024",
              "longitude": "-95.712891"
            }
          }
        }
      }
    ]
  },
  "subscription": [
    {
      "meta": {
        "trial_ends_at": null,
        "grace_period_ends_at": null
      },
      "plans": [
        {
          "name": "Football Enterprise",
          "features": ["TV Stations", "Live Coordinates"]
        }
      ]
    }
  ]
}
```

### B. Regional Broadcast Logic in Flutter
To ensure users only see broadcasters active in their country, compare the user's localized country code (derived from geo-IP or user profile) with the country's `iso2` code returned in the payload:

```dart
// Mock matching function for filtering regional TV stations
List<TvStation> getBroadcastersForUser(Fixture fixture, String userCountryIso2) {
  return fixture.tvstations.where((tvStation) {
    // If the country node is null, it might be a global/regional broadcast
    if (tvStation.countryIso2 == null) return true;
    return tvStation.countryIso2.toUpperCase() == userCountryIso2.toUpperCase();
  }).toList();
}
```

### C. Deep-Link Routing Mapper
Instead of opening a generic broadcaster home page, you can dynamically build direct streaming link paths or launch native applications via URL Schemes using the `url_launcher` package:

```dart
import 'package:url_launcher/url_launcher.dart';

class BroadcastRouteManager {
  // Mapping specific tv station IDs to deep links or official apps
  static const Map<int, String> _stationDeepLinks = {
    89: "paramountplus://", // Paramount+ iOS/Android Scheme
    124: "skygo://",        // Sky Go UK App Scheme
  };

  static Future<void> launchBroadcaster(int stationId, String fallbackWebUrl) async {
    final String? appScheme = _stationDeepLinks[stationId];
    
    if (appScheme != null) {
      final Uri appUri = Uri.parse(appScheme);
      if (await canLaunchUrl(appUri)) {
        await launchUrl(appUri, mode: LaunchMode.externalApplication);
        return;
      }
    }
    
    // Fallback: Open the web link
    final Uri webUri = Uri.parse(fallbackWebUrl);
    await launchUrl(webUri, mode: LaunchMode.externalBrowser);
  }
}
```

---

## 3. Option 2: Live 2D Match Center Widgets

To create a highly engaging visual match tracker that shows real-time possession, player positions, ball trajectory, corners, cards, and shots:

1. **Licensing**: Acquire a widget subscription from [API-SPORTS (API-Football)](https://api-sports.io/) or [TheSports](https://www.thesports.com/).
2. **Hosting**: Both providers supply responsive JS snippets. Host these widgets on your own web server (e.g., `https://widgets.ticksport.com/match-tracker?fixture_id=XYZ`) or use their hosted URL direct link parameters.
3. **Integration**: Embed the widget inside Flutter using the `flutter_inappwebview` package.

### Implementation Screen Code:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class PremiumLiveMatchScreen extends StatefulWidget {
  final String fixtureId;
  final String matchWidgetUrl; // e.g., "https://widgets.ticksport.com/match-tracker?fixtureId=18524312"

  const PremiumLiveMatchScreen({
    Key? key,
    required this.fixtureId,
    required this.matchWidgetUrl,
  }) : super(key: key);

  @override
  State<PremiumLiveMatchScreen> createState() => _PremiumLiveMatchScreenState();
}

class _PremiumLiveMatchScreenState extends State<PremiumLiveMatchScreen> {
  InAppWebViewController? webViewController;
  bool isLoading = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Premium Live Match Center"),
        backgroundColor: const Color(0xFF1E1E2C),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => webViewController?.reload(),
          )
        ],
      ),
      body: Stack(
        children: [
          InAppWebView(
            initialUrlRequest: URLRequest(
              url: WebUri(widget.matchWidgetUrl),
            ),
            initialSettings: InAppWebViewSettings(
              javaScriptEnabled: true,
              allowsInlineMediaPlayback: true,
              useWideViewPort: true,
              loadWithOverviewMode: true,
              supportZoom: false,
              // Optimized for widget-only iframe pages
              verticalScrollBarEnabled: false,
              horizontalScrollBarEnabled: false,
            ),
            onWebViewCreated: (controller) {
              webViewController = controller;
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
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3F51B5)),
              ),
            ),
        ],
      ),
    );
  }
}
```

---

## 4. App Store-Compliant Paywall Gating

If you want to restrict this feature to premium subscribers, you **must** use official in-app purchases (IAP) or subscription models. Using custom card payment processors (like Stripe or Flutterwave) for digital content unlocked inside the app is a direct violation of Apple Guideline 3.1.1 and will result in app rejection.

### Architecture with RevenueCat

The recommended workflow utilizes **RevenueCat** for easy cross-platform receipt validation and entitlement management.

```mermaid
graph TD
    A[User clicks 'Watch Live' or 'Live Center'] --> B{Check Subscription Status}
    B -- Active Premium --> C[Navigate to Live Screen/Webview]
    B -- Not Active / Free User --> D[Display Premium Subscription Paywall]
    D --> E[User purchases subscription via Apple IAP / Google Play Billing]
    E --> F[RevenueCat validates receipt]
    F --> G[Unlock Access & Redirect to Live Center]
```

### Flutter Implementation of Paywall Gate:

Ensure you wrap your navigation handlers in a check for the user's active entitlement:

```dart
// Example using RevenueCat (purchases_flutter)
import 'package:purchases_flutter/purchases_flutter.dart';

void handleLiveCenterNavigation(BuildContext context, String fixtureId, String widgetUrl) async {
  try {
    CustomerInfo customerInfo = await Purchases.getCustomerInfo();
    
    // Check if the user has your specific entitlement active (e.g. 'premium_access')
    if (customerInfo.entitlements.all['premium_access']?.isActive == true) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PremiumLiveMatchScreen(
            fixtureId: fixtureId,
            matchWidgetUrl: widgetUrl,
          ),
        ),
      );
    } else {
      // User is not premium, show the subscription paywall
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => const PremiumPaywallBottomSheet(),
      );
    }
  } catch (e) {
    // Handle error gracefully (e.g., fallback check or error dialog)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Error checking subscription status: $e")),
    );
  }
}
```

---

## 5. Paywall UI Design Guidelines (for App Store Approval)

To avoid rejection during App Store Review, your subscription paywall must contain:

1. **Clear Pricing**: Explicitly display the billing frequency (e.g., "$4.99 / Month" or "$39.99 / Year").
2. **Subscription Duration**: Explicitly clarify that it is an auto-renewing subscription.
3. **Terms & Privacy**: Clickable links to your **Terms of Use (EULA)** (Apple requires reference to their standard EULA if you don't host your own) and **Privacy Policy**.
4. **Restore Button**: A prominent "Restore Purchases" button that allows users to re-sync their Apple ID / Google Account purchase history if they reinstall the app.
