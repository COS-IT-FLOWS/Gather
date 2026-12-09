import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/providers/auth_provider.dart';
import 'package:global_configuration/global_configuration.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FakeThrowingGoogleSignIn extends Fake implements GoogleSignIn {
  @override
  Future<GoogleSignInAccount?> signIn() async {
    throw PlatformException(
      code: 'sign_in_failed',
      message: 'com.google.android.gms.common.api.ApiException: 10:',
    );
  }
}

class FakeUser extends Fake implements User {
  @override
  final String id;

  FakeUser(this.id);
}

class FakeSession extends Fake implements Session {
  @override
  final User user;

  FakeSession({String userId = 'oauth-user-1'}) : user = FakeUser(userId);
}

class FakeGoTrueClient extends Fake implements GoTrueClient {
  Session? sessionToReturn;
  Stream<AuthState> authStateStream = const Stream<AuthState>.empty();
  String? lastPhoneNumber;
  OtpChannel? lastChannel;
  String? lastOAuthRedirectTo;
  Uri? lastCallbackUri;
  Exception? otpExceptionToThrow;
  bool signOutCalled = false;

  @override
  Session? get currentSession => sessionToReturn;

  @override
  Stream<AuthState> get onAuthStateChange => authStateStream;

  @override
  Future<void> signInWithOtp({
    String? email,
    String? phone,
    String? emailRedirectTo,
    bool? shouldCreateUser,
    Map<String, dynamic>? data,
    String? captchaToken,
    OtpChannel channel = OtpChannel.sms,
  }) async {
    if (otpExceptionToThrow != null) {
      throw otpExceptionToThrow!;
    }
    lastPhoneNumber = phone;
    lastChannel = channel;
  }

  @override
  Future<OAuthResponse> getOAuthSignInUrl({
    required OAuthProvider provider,
    String? redirectTo,
    String? scopes,
    Map<String, String>? queryParams,
  }) async {
    lastOAuthRedirectTo = redirectTo;
    return OAuthResponse(
      provider: provider,
      url:
          'https://vwwzykqgdagcnccwdkdv.supabase.co/auth/v1/authorize?provider=google&redirect_to=$redirectTo',
    );
  }

  @override
  Future<AuthSessionUrlResponse> getSessionFromUrl(
    Uri originUrl, {
    bool storeSession = true,
  }) async {
    lastCallbackUri = originUrl;
    return AuthSessionUrlResponse(
      session: FakeSession(userId: 'google-user-123'),
      redirectType: null,
    );
  }

  @override
  Future<void> signOut({SignOutScope scope = SignOutScope.local}) async {
    signOutCalled = true;
  }
}

class FakeSupabaseClient extends Fake implements SupabaseClient {
  final FakeGoTrueClient fakeAuth;

  FakeSupabaseClient(this.fakeAuth);

  @override
  GoTrueClient get auth => fakeAuth;
}

void main() {
  late FakeGoTrueClient fakeGoTrueClient;
  late FakeSupabaseClient fakeSupabaseClient;
  late SignInProvider signInProvider;

  setUp(() {
    fakeGoTrueClient = FakeGoTrueClient();
    fakeSupabaseClient = FakeSupabaseClient(fakeGoTrueClient);
    signInProvider = SignInProvider(fakeSupabaseClient);
  });

  group('SignInProvider', () {
    test('initial values are set correctly', () {
      expect(signInProvider.isLoggedIn, false);
      expect(signInProvider.userId, '');
      expect(signInProvider.otpValue, '');
    });

    test('signInWithPhoneNumber sets phone number and calls signInWithOtp',
        () async {
      const phoneNumber = '1234567890';

      final result = await signInProvider.signInWithPhoneNumber(phoneNumber);

      expect(result, isTrue);
      expect(fakeGoTrueClient.lastPhoneNumber, phoneNumber);
      expect(fakeGoTrueClient.lastChannel, OtpChannel.sms);
      expect(signInProvider.isLoggedIn, false);
      expect(signInProvider.userId, '');
    });

    test('signing out', () async {
      fakeGoTrueClient.authStateStream =
          Stream.value(AuthState(AuthChangeEvent.signedOut, FakeSession()));

      await signInProvider.signOut();

      expect(fakeGoTrueClient.signOutCalled, isTrue);
      expect(signInProvider.isLoggedIn, isFalse);
    });

    test('loopback OAuth exchanges PKCE code and closes browser', () async {
      var browserClosed = false;
      Uri? launchedUri;
      final provider = SignInProvider(
        fakeSupabaseClient,
        launchOAuthUrl: (uri) async {
          launchedUri = uri;
          final redirectUri =
              Uri.parse(uri.queryParameters['redirect_to']!);
          final client = HttpClient();
          final req = await client.getUrl(
            Uri.parse('http://127.0.0.1:${redirectUri.port}/?code=pkce_test_code'),
          );
          final res = await req.close();
          expect(res.statusCode, HttpStatus.ok);
          client.close();
          return true;
        },
        closeInAppBrowser: () async {
          browserClosed = true;
        },
      );

      final userId = await provider.signInWithLoopbackOAuth(port: 0);

      expect(userId, 'google-user-123');
      expect(provider.isLoggedIn, isTrue);
      expect(browserClosed, isTrue);
      expect(launchedUri, isNotNull);
      expect(fakeGoTrueClient.lastCallbackUri?.queryParameters['code'],
          'pkce_test_code');
    });

    test('loopback OAuth can be cancelled cleanly', () async {
      final provider = SignInProvider(
        fakeSupabaseClient,
        launchOAuthUrl: (_) async => true,
        closeInAppBrowser: () async {},
      );

      final future = provider.signInWithLoopbackOAuth(port: 0);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      provider.cancelPendingOAuth();

      await expectLater(future, throwsA(isA<OAuthCancelledException>()));
      expect(provider.isLoggedIn, isFalse);
      expect(provider.errorMessage, isNull);
    });

    test(
        'loopback OAuth ignores false return when Safari closes after sign-in',
        () async {
      final closeCompleter = Completer<void>();
      final provider = SignInProvider(
        fakeSupabaseClient,
        launchOAuthUrl: (uri) async {
          final redirectUri = Uri.parse(uri.queryParameters['redirect_to']!);
          final client = HttpClient();
          final req = await client.getUrl(
            Uri.parse(
                'http://127.0.0.1:${redirectUri.port}/?code=ios_dismiss_code'),
          );
          await req.close();
          client.close();
          await closeCompleter.future;
          // Simulates url_launcher_ios returning false (InAppLoadResult.dismissed).
          return false;
        },
        closeInAppBrowser: () async {
          if (!closeCompleter.isCompleted) closeCompleter.complete();
        },
      );

      final userId = await provider.signInWithLoopbackOAuth(port: 0);

      expect(userId, 'google-user-123');
      expect(provider.isLoggedIn, isTrue);
      expect(provider.errorMessage, isNull);
    });

    test('loopback OAuth treats Safari dismissal before login as cancelled',
        () async {
      final provider = SignInProvider(
        fakeSupabaseClient,
        launchOAuthUrl: (_) async => false,
        closeInAppBrowser: () async {},
      );

      await expectLater(
        provider.signInWithLoopbackOAuth(port: 0),
        throwsA(isA<OAuthCancelledException>()),
      );
      expect(provider.isLoggedIn, isFalse);
      expect(provider.errorMessage, isNull);
    });

    test('signInWithPhoneNumber translates Twilio 20003 account inactive error',
        () async {
      fakeGoTrueClient.otpExceptionToThrow = AuthException(
        'Error sending confirmation OTP to provider: account AC9525 with status 4 is not active https://www.twilio.com/docs/errors/20003',
      );

      final result = await signInProvider.signInWithPhoneNumber('+917012941770');

      expect(result, isFalse);
      expect(
        signInProvider.errorMessage,
        contains('SMS OTP is temporarily unavailable'),
      );
    });

    test(
        'Android Google Sign-In falls back to loopback OAuth on signing failure',
        () async {
      GlobalConfiguration().loadFromMap(<String, dynamic>{
        'SUPABASE_GOOGLE_AUTH_WEB_CLIENT_ID': 'test-web-client-id',
      });

      final provider = SignInProvider(
        fakeSupabaseClient,
        createGoogleSignIn: ({clientId, serverClientId}) =>
            FakeThrowingGoogleSignIn(),
        launchOAuthUrl: (uri) async {
          final redirectUri = Uri.parse(uri.queryParameters['redirect_to']!);
          final client = HttpClient();
          final req = await client.getUrl(
            Uri.parse(
                'http://127.0.0.1:${redirectUri.port}/?code=android_fallback_code'),
          );
          await req.close();
          client.close();
          return true;
        },
        closeInAppBrowser: () async {},
      );

      final userId = await provider.signInWithGoogleForPlatform(
        isIos: false,
        isAndroid: true,
        loopbackPort: 0,
      );

      expect(userId, 'google-user-123');
      expect(provider.isLoggedIn, isTrue);
      expect(
        fakeGoTrueClient.lastCallbackUri?.queryParameters['code'],
        'android_fallback_code',
      );
    });
  });
}
