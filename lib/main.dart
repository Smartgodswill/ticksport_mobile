import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ticksport/firebase_options.dart';
import 'core/services/notification_service.dart';
import 'config/routes/app_router.dart';
import 'core/cache/cache_manager.dart';
import 'core/providers/app_data_provider.dart';
import 'core/theme/theme_barrel.dart';

// Must be a top-level function and registered before Firebase.initializeApp.
@pragma('vm:entry-point')
Future<void> _backgroundHandler(RemoteMessage message) async {
  debugPrint('FCM background message: ${message.messageId}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Register the background handler FIRST — before any other Firebase call.
  FirebaseMessaging.onBackgroundMessage(_backgroundHandler);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await CacheManager().init();
  final container = ProviderContainer();

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const TickSportApp(),
    ),
  );

  // Init after the first frame so plugin channels are fully established.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    container.read(notificationServiceProvider).init();
  });
}

class TickSportApp extends ConsumerWidget {
  const TickSportApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(appDataProvider.select((s) => s.themeMode));

    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) => MaterialApp.router(
        title: 'TickSport',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        routerConfig: ref.watch(appRouterProvider),
      ),
    );
  }
}
