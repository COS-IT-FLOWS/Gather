import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/models/hazard_data_model.dart';
import 'package:gather/models/user_data_model.dart';
import 'package:gather/providers/auth_provider.dart';
import 'package:gather/providers/database_provider.dart';
import 'package:gather/providers/datetime_provider.dart';
import 'package:gather/providers/profile_provider.dart';
import 'package:gather/screens/about_us_widget.dart';
import 'package:gather/screens/auth_widget.dart';
import 'package:gather/screens/contact_us_widget.dart';
import 'package:gather/screens/event_report_widget.dart';
import 'package:gather/screens/home_page_widget.dart';
import 'package:gather/screens/notification_widget.dart';
import 'package:gather/screens/otp_input_widget.dart';
import 'package:gather/screens/user_profile_widget.dart';
import 'package:gather/theme/app_theme.dart';
import 'package:global_configuration/global_configuration.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class _DemoSignInProvider extends Fake
    with ChangeNotifier
    implements SignInProvider {
  @override
  String get userId => 'demo-observer-1';

  @override
  bool get isLoggedIn => true;

  @override
  String get phoneNumber => '+91 98765 43210';

  @override
  String get otpValue => '';

  @override
  String? get errorMessage => null;
}

class _DemoDatabaseProvider extends Fake
    with ChangeNotifier
    implements DatabaseProvider {
  @override
  String userId = 'demo-observer-1';

  @override
  String get effectiveUserId => userId;

  @override
  String? get lastError => null;

  @override
  List<RecentObservation> get recentObservations => [
        RecentObservation(
          paramType: 'RAINFALL',
          stationId: 'CSRF001',
          value: 24.5,
          unit: 'mm',
          timestamp: DateTime(2026, 12, 8, 8, 30),
        ),
        RecentObservation(
          paramType: 'RIVER',
          stationId: 'CSRV002',
          value: 2.15,
          unit: 'm',
          timestamp: DateTime(2026, 12, 7, 17, 15),
        ),
      ];

  @override
  Future<String> insertHazardEventDataAndGetHazardId(
          HazardDataModel hazardData) async =>
      'hazard-demo-1';

  @override
  Future<bool> uploadFiles(
          dynamic hazardId, dynamic pickedImages, dynamic savedFilePath) async =>
      true;

  @override
  Future<bool> insertUserData(UserDataModel userData) async => true;

  @override
  Future<bool> insertWeatherData(
    dynamic parameter,
    dynamic timeStamp,
    dynamic stationId,
    dynamic parameterValue,
  ) async =>
      true;

  @override
  Future<UserDataModel> readUserData(dynamic userId) async => UserDataModel(
        firstName: 'Alphy',
        lastName: 'Pulleli',
        phoneNumber: '+91 98765 43210',
        emailAddress: 'observer@equinoct.org',
        occupation: 'Community Observer',
        userAge: 28,
        gender: 'Other',
        stationIds: ['CSRF001', 'CSRV002', 'CSGW004', 'CSTD003'],
      );

  @override
  void updateUserId(String newUserId) {
    userId = newUserId;
  }
}

Future<void> _loadFontsAndConfig() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await GlobalConfiguration().loadFromAsset('app_settings.default');

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  for (final channel in const [
    'xyz.luan/audioplayers',
    'xyz.luan/audioplayers.global',
    'xyz.luan/audioplayers.global/events',
    'com.llfbandit.record/messages',
    'plugins.flutter.io/path_provider',
  ]) {
    messenger.setMockMethodCallHandler(
      MethodChannel(channel),
      (call) async {
        if (call.method == 'getApplicationDocumentsDirectory') {
          return '.';
        }
        return null;
      },
    );
  }

  final robotoData = await rootBundle.load('assets/fonts/RobotoRegular.ttf');
  final robotoLoader = FontLoader('Roboto')..addFont(Future.value(robotoData));
  await robotoLoader.load();

  try {
    final iconsData = await rootBundle.load('fonts/MaterialIcons-Regular.otf');
    final iconsLoader = FontLoader('MaterialIcons')
      ..addFont(Future.value(iconsData));
    await iconsLoader.load();
  } catch (_) {}
}

Future<void> _captureScreen(
  WidgetTester tester,
  Widget child,
  String filename, {
  Future<void> Function(WidgetTester tester)? interact,
}) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final auth = _DemoSignInProvider();
  final db = _DemoDatabaseProvider();
  final dt = DateTimeProvider();
  final profile = ProfileProvider()
    ..setStationIds(['CSRF001', 'CSRV002', 'CSGW004', 'CSTD003']);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SignInProvider>.value(value: auth),
        ChangeNotifierProvider<DatabaseProvider>.value(value: db),
        ChangeNotifierProvider<DateTimeProvider>.value(value: dt),
        ChangeNotifierProvider<ProfileProvider>.value(value: profile),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: GatherTheme.lightTheme,
        home: child,
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 200));

  await tester.runAsync(() async {
    final context = tester.element(find.byType(MaterialApp));
    for (final asset in const [
      'assets/logos/gather_splash.png',
      'assets/logos/equinoct_logo.png',
      'assets/images/data_param_rainfall.png',
      'assets/images/data_param_river.png',
      'assets/images/data_param_well.png',
      'assets/images/data_param_tide.png',
    ]) {
      await precacheImage(AssetImage(asset), context);
    }
  });
  await tester.pump(const Duration(milliseconds: 200));

  if (interact != null) {
    await interact(tester);
    await tester.pump(const Duration(milliseconds: 200));
  }

  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('../docs/screenshots/$filename'),
  );
}

void main() {
  setUpAll(() async {
    await _loadFontsAndConfig();
  });

  testWidgets('01_login_screen', (tester) async {
    await _captureScreen(
      tester,
      const AuthenticationWidget(),
      '01_login_screen.png',
    );
  });

  testWidgets('02_email_signin_sheet', (tester) async {
    await _captureScreen(
      tester,
      const AuthenticationWidget(),
      '02_email_signin_sheet.png',
      interact: (t) async {
        await t.tap(find.text('Sign In'));
        await t.pumpAndSettle();
      },
    );
  });

  testWidgets('03_otp_screen', (tester) async {
    await _captureScreen(
      tester,
      OtpInputWidget(),
      '03_otp_screen.png',
    );
  });

  testWidgets('04_home_dashboard', (tester) async {
    await _captureScreen(
      tester,
      const HomePageWidget(),
      '04_home_dashboard.png',
    );
  });

  testWidgets('05_drawer_menu', (tester) async {
    await _captureScreen(
      tester,
      const HomePageWidget(),
      '05_drawer_menu.png',
      interact: (t) async {
        final scaffoldState =
            t.state<ScaffoldState>(find.byType(Scaffold).last);
        scaffoldState.openDrawer();
        await t.pumpAndSettle();
      },
    );
  });

  testWidgets('06_rainfall_entry_sheet', (tester) async {
    await _captureScreen(
      tester,
      const HomePageWidget(),
      '06_rainfall_entry_sheet.png',
      interact: (t) async {
        await t.tap(find.text('Rainfall'));
        await t.pumpAndSettle();
      },
    );
  });

  testWidgets('07_hazard_report_screen', (tester) async {
    await _captureScreen(
      tester,
      EventReportWidget(
        picker: ImagePicker(),
        config: GlobalConfiguration(),
      ),
      '07_hazard_report_screen.png',
    );
  });

  testWidgets('08_profile_screen', (tester) async {
    await _captureScreen(
      tester,
      ProfileWidget(),
      '08_profile_screen.png',
    );
  });

  testWidgets('09_notifications_screen', (tester) async {
    await _captureScreen(
      tester,
      NotificationWidget(),
      '09_notifications_screen.png',
    );
  });

  testWidgets('10_contact_us_screen', (tester) async {
    await _captureScreen(
      tester,
      ContactUsPage(),
      '10_contact_us_screen.png',
    );
  });

  testWidgets('11_about_us_screen', (tester) async {
    await _captureScreen(
      tester,
      AboutUsPage(),
      '11_about_us_screen.png',
    );
  });
}
