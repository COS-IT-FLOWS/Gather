// coverage:ignore-file
import 'package:flutter/material.dart';
import 'package:gather/providers/auth_provider.dart';
import 'package:gather/providers/database_provider.dart';
import 'package:gather/providers/datetime_provider.dart';
import 'package:gather/providers/profile_provider.dart';
import 'package:gather/routes/app_routes.dart';
import 'package:gather/theme/app_theme.dart';
import 'package:global_configuration/global_configuration.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

var globalMessengerKey = GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GlobalConfiguration().loadFromAsset("app_settings");
  await Supabase.initialize(
    url: GlobalConfiguration().get('SUPABASE_URL'),
    anonKey: GlobalConfiguration().get('SUPABASE_ANON_KEY'),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SignInProvider>(
          create: (_) => SignInProvider(supabase),
        ),
        ChangeNotifierProxyProvider<SignInProvider, DatabaseProvider>(
          create: (context) => DatabaseProvider(
            supabase,
            context.read<SignInProvider>().userId,
          ),
          update: (_, auth, db) {
            final provider = db ?? DatabaseProvider(supabase, auth.userId);
            provider.updateUserId(auth.userId);
            return provider;
          },
        ),
        ChangeNotifierProvider<DateTimeProvider>(
          create: (_) => DateTimeProvider(),
        ),
        ChangeNotifierProvider<ProfileProvider>(
          create: (_) => ProfileProvider(),
        ),
      ],
      child: GatherApp(),
    ),
  );
}

final supabase = Supabase.instance.client;

class GatherApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gather',
      debugShowCheckedModeBanner: false,
      theme: GatherTheme.lightTheme,
      scaffoldMessengerKey: globalMessengerKey,
      routes: AppRoutes.routes(),
      initialRoute: Provider.of<SignInProvider>(context).isLoggedIn
          ? '/home'
          : '/authentication',
    );
  }
}

Future<void> onSelectNotification(String payload) async {
  debugPrint('Notification payload: $payload');
}
