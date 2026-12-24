import '../flutter_tool.dart';
import '../output.dart';
import '../project.dart';

/// A Firebase service `getx_mvp add` can install.
enum FirebaseService {
  messaging('firebase_messaging'),
  crashlytics('firebase_crashlytics'),
  analytics('firebase_analytics');

  const FirebaseService(this.package);

  final String package;
}

const _initializer = 'lib/features/app/app_initializer.dart';
const _marker = 'getx_mvp:services';

String _bootstrap(String package) => '''
import 'package:firebase_core/firebase_core.dart';
import 'package:$package/core/utils/logger.dart';

/// Starts Firebase once. Until the project is configured the app still runs:
/// the failure is logged and Firebase-backed services stay off.
///
/// To configure, run `flutterfire configure`. It adds the native config
/// files and `lib/firebase_options.dart`; then pass
/// `options: DefaultFirebaseOptions.currentPlatform` below.
class FirebaseBootstrap {
  const FirebaseBootstrap._();

  static bool _ready = false;

  /// Whether Firebase started. Services check this before doing anything.
  static bool get isReady => _ready;

  static Future<void> init() async {
    if (_ready) return;
    try {
      await Firebase.initializeApp();
      _ready = true;
    } on Object catch (error) {
      Logger.error(
        'Firebase is not configured yet. Run "flutterfire configure".',
        error,
      );
    }
  }
}
''';

String _messaging(String package) => '''
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:$package/core/firebase/firebase_bootstrap.dart';
import 'package:$package/core/utils/logger.dart';

/// Push notifications through Firebase Cloud Messaging.
class PushNotificationService extends GetxService {
  /// The device token to register with your backend, once known.
  final RxnString token = RxnString();

  Future<PushNotificationService> init() async {
    if (!FirebaseBootstrap.isReady) return this;
    final messaging = FirebaseMessaging.instance;
    try {
      await messaging.requestPermission();
      token.value = await messaging.getToken();
      messaging.onTokenRefresh.listen((value) => token.value = value);
      FirebaseMessaging.onMessage.listen(_onForegroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen(_onOpened);
      final initial = await messaging.getInitialMessage();
      if (initial != null) _onOpened(initial);
    } on Object catch (error, stackTrace) {
      Logger.error('Push notifications could not start', error, stackTrace);
    }
    return this;
  }

  void _onForegroundMessage(RemoteMessage message) {
    Logger.info('Push received: \${message.notification?.title}');
  }

  /// Called when the user taps a notification. Route from `message.data`.
  void _onOpened(RemoteMessage message) {
    Logger.info('Push opened: \${message.data}');
  }
}
''';

String _crashlytics(String package) => '''
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:$package/core/firebase/firebase_bootstrap.dart';

/// Crash reporting through Firebase Crashlytics. Off in debug builds.
class CrashlyticsService {
  const CrashlyticsService._();

  static Future<void> init() async {
    if (!FirebaseBootstrap.isReady) return;
    final crashlytics = FirebaseCrashlytics.instance;
    await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
    FlutterError.onError = crashlytics.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      crashlytics.recordError(error, stack, fatal: true);
      return true;
    };
  }

  /// Ties reports to a user. Pass null on logout.
  static Future<void> setUser(String? id) async {
    if (!FirebaseBootstrap.isReady) return;
    await FirebaseCrashlytics.instance.setUserIdentifier(id ?? '');
  }

  /// Reports a handled error.
  static Future<void> record(Object error, StackTrace? stackTrace) async {
    if (!FirebaseBootstrap.isReady) return;
    await FirebaseCrashlytics.instance.recordError(error, stackTrace);
  }
}
''';

String _analytics(String package) => '''
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:$package/core/firebase/firebase_bootstrap.dart';

/// Event tracking through Firebase Analytics.
class AnalyticsService {
  const AnalyticsService._();

  static Future<void> logEvent(
    String name, {
    Map<String, Object>? parameters,
  }) async {
    if (!FirebaseBootstrap.isReady) return;
    await FirebaseAnalytics.instance.logEvent(
      name: name,
      parameters: parameters,
    );
  }

  static Future<void> logScreen(String screenName) async {
    if (!FirebaseBootstrap.isReady) return;
    await FirebaseAnalytics.instance.logScreenView(screenName: screenName);
  }

  /// Ties events to a user. Pass null on logout.
  static Future<void> setUser(String? id) async {
    if (!FirebaseBootstrap.isReady) return;
    await FirebaseAnalytics.instance.setUserId(id: id);
  }
}
''';

/// Adds a Firebase service: dependency, service file and start-up line.
Future<void> addFirebaseService({
  required Project project,
  required FileWriter writer,
  required Output out,
  required FlutterTool tool,
  required FirebaseService service,
  bool pubAdd = true,
}) async {
  final package = project.packageName;
  if (writer.read(_initializer) == null) {
    throw CliException(
      '$_initializer not found. This command needs a project created by '
      'getx_mvp.',
    );
  }

  writer.write(
    'lib/core/firebase/firebase_bootstrap.dart',
    _bootstrap(package),
  );
  final imports = [
    "import 'package:$package/core/firebase/firebase_bootstrap.dart';",
  ];
  final lines = ['await FirebaseBootstrap.init();'];

  switch (service) {
    case FirebaseService.messaging:
      const path = 'lib/core/push_notification/push_notification_service.dart';
      writer.write(path, _messaging(package));
      imports.add("import 'package:$package/${path.substring(4)}';");
      lines.add(
          'await Get.putAsync(() => PushNotificationService().init(), permanent: true);');
    case FirebaseService.crashlytics:
      const path = 'lib/core/services/crashlytics_service.dart';
      writer.write(path, _crashlytics(package));
      imports.add("import 'package:$package/${path.substring(4)}';");
      lines.add('await CrashlyticsService.init();');
    case FirebaseService.analytics:
      const path = 'lib/core/services/analytics_service.dart';
      writer.write(path, _analytics(package));
  }

  final patched = writer.insertAtMarker(_initializer, _marker, lines);
  if (patched) {
    writer.addImports(_initializer, imports);
  } else {
    out.warn(
      'The "// $_marker" line is missing from $_initializer. Add these lines '
      'to AppInitializer.init yourself:\n  ${lines.join('\n  ')}',
    );
  }

  final services = project.config.services;
  if (!services.contains(service.name)) services.add(service.name);
  writer.saveConfig();

  if (writer.dryRun || !pubAdd) return;
  await tool.runOrThrow(
      'flutter',
      [
        'pub',
        'add',
        'firebase_core',
        service.package,
      ],
      workingDirectory: project.root.path);
}
