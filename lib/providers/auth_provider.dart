// coverage:ignore-file
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:global_configuration/global_configuration.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

typedef OAuthUrlLauncher = Future<bool> Function(Uri url);
typedef InAppBrowserCloser = Future<void> Function();
typedef GoogleSignInFactory = GoogleSignIn Function({
  String? clientId,
  String? serverClientId,
});

class OAuthCancelledException implements Exception {
  const OAuthCancelledException();

  @override
  String toString() => 'Google sign-in was cancelled.';
}

class SignInProvider with ChangeNotifier {
  final SupabaseClient _supabaseClient;
  final OAuthUrlLauncher _launchOAuthUrl;
  final InAppBrowserCloser _closeInAppBrowser;
  final GoogleSignInFactory _createGoogleSignIn;
  StreamSubscription<AuthState>? _authSubscription;
  Completer<String>? _pendingOAuthCompleter;
  Future<void>? _activeLoopbackCleanup;

  bool _isLoggedIn = false;
  String _userId = '';
  String _phoneNumber = '';
  String _otpValue = '';
  String? _errorMessage;

  String get userId => _userId;
  bool get isLoggedIn => _isLoggedIn;
  String get phoneNumber => _phoneNumber;
  String get otpValue => _otpValue;
  String? get errorMessage => _errorMessage;

  SignInProvider(
    this._supabaseClient, {
    OAuthUrlLauncher? launchOAuthUrl,
    InAppBrowserCloser? closeInAppBrowser,
    GoogleSignInFactory? createGoogleSignIn,
  })  : _launchOAuthUrl = launchOAuthUrl ??
            ((uri) => launchUrl(uri, mode: LaunchMode.inAppBrowserView)),
        _closeInAppBrowser = closeInAppBrowser ?? closeInAppWebView,
        _createGoogleSignIn = createGoogleSignIn ??
            (({String? clientId, String? serverClientId}) => GoogleSignIn(
                  clientId: clientId,
                  serverClientId: serverClientId,
                )) {
    final currentSession = _supabaseClient.auth.currentSession;
    if (currentSession != null) {
      _isLoggedIn = true;
      _userId = currentSession.user.id;
    }

    _authSubscription = _supabaseClient.auth.onAuthStateChange.listen((data) {
      final AuthChangeEvent event = data.event;
      final Session? session = data.session;
      if (event == AuthChangeEvent.signedIn ||
          event == AuthChangeEvent.initialSession ||
          event == AuthChangeEvent.tokenRefreshed) {
        if (session != null) {
          _isLoggedIn = true;
          _userId = session.user.id;
          _errorMessage = null;
          notifyListeners();
        }
      } else if (event == AuthChangeEvent.signedOut) {
        _isLoggedIn = false;
        _userId = '';
        notifyListeners();
      }
    });
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void cancelPendingOAuth() {
    if (_pendingOAuthCompleter != null && !_pendingOAuthCompleter!.isCompleted) {
      _errorMessage = null;
      _pendingOAuthCompleter!.completeError(const OAuthCancelledException());
    }
  }

  Future<bool> signInWithPhoneNumber(String phoneNumber) async {
    _errorMessage = null;
    _phoneNumber = phoneNumber;
    try {
      await _supabaseClient.auth
          .signInWithOtp(phone: phoneNumber, channel: OtpChannel.sms);
      notifyListeners();
      return true;
    } catch (e) {
      final raw = e is AuthException ? e.message : e.toString();
      final lower = raw.toLowerCase();
      if (lower.contains('twilio') ||
          lower.contains('20003') ||
          lower.contains('is not active')) {
        _errorMessage =
            'SMS OTP is temporarily unavailable on the server. Please use Continue with Google or Continue with Email.';
      } else {
        _errorMessage = raw;
      }
      notifyListeners();
      return false;
    }
  }

  Future<void> verifyOtp(String otp) async {
    _errorMessage = null;
    try {
      final AuthResponse response = await _supabaseClient.auth.verifyOTP(
        phone: _phoneNumber,
        token: otp,
        type: OtpType.sms,
      );
      if (response.user != null) {
        _isLoggedIn = true;
        _userId = response.user!.id;
      } else {
        _errorMessage = 'Invalid or expired verification code.';
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = e is AuthException ? e.message : e.toString();
      notifyListeners();
    }
  }

  Future<bool> signInWithEmail(String email, String password) async {
    _errorMessage = null;
    try {
      final response = await _supabaseClient.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      if (response.user != null) {
        _isLoggedIn = true;
        _userId = response.user!.id;
        notifyListeners();
        return true;
      }
      _errorMessage = 'Invalid email or password.';
      notifyListeners();
      return false;
    } catch (e) {
      final raw = e is AuthException ? e.message : e.toString();
      final lower = raw.toLowerCase();
      if (lower.contains('twilio') ||
          lower.contains('20003') ||
          lower.contains('is not active')) {
        _errorMessage =
            'SMS OTP is temporarily unavailable on the server. Please use Continue with Google or Continue with Email.';
      } else {
        _errorMessage = raw;
      }
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUpWithEmail(String email, String password) async {
    _errorMessage = null;
    try {
      final response = await _supabaseClient.auth.signUp(
        email: email.trim(),
        password: password,
      );
      if (response.session != null && response.user != null) {
        _isLoggedIn = true;
        _userId = response.user!.id;
        notifyListeners();
        return true;
      }
      if (response.user != null) {
        _errorMessage =
            'Confirmation email sent to ${email.trim()}. Verify your inbox, then sign in.';
        notifyListeners();
        return false;
      }
      _errorMessage = 'Unable to create account.';
      notifyListeners();
      return false;
    } catch (e) {
      final raw = e is AuthException ? e.message : e.toString();
      final lower = raw.toLowerCase();
      if (lower.contains('twilio') ||
          lower.contains('20003') ||
          lower.contains('is not active')) {
        _errorMessage =
            'SMS OTP is temporarily unavailable on the server. Please use Continue with Google or Continue with Email.';
      } else {
        _errorMessage = raw;
      }
      notifyListeners();
      return false;
    }
  }

  Future<String> signInWithGoogle() => signInWithGoogleForPlatform(
        isIos: !kIsWeb && Platform.isIOS,
        isAndroid: !kIsWeb && Platform.isAndroid,
      );

  @visibleForTesting
  Future<String> signInWithGoogleForPlatform({
    required bool isIos,
    required bool isAndroid,
    int loopbackPort = 3000,
  }) async {
    _errorMessage = null;
    final webClientId =
        GlobalConfiguration().getValue('SUPABASE_GOOGLE_AUTH_WEB_CLIENT_ID')
            as String?;
    final iosClientId =
        GlobalConfiguration().getValue('SUPABASE_GOOGLE_AUTH_IOS_CLIENT_ID')
            as String?;

    if (isIos && (iosClientId == null || iosClientId.isEmpty)) {
      // Fall back to Supabase OAuth via Safari + loopback callback server on port 3000.
      return signInWithLoopbackOAuth(port: loopbackPort);
    }

    final GoogleSignIn googleSignIn = _createGoogleSignIn(
      clientId: isIos ? iosClientId : null,
      serverClientId: webClientId,
    );

    final GoogleSignInAccount? googleUser;
    try {
      googleUser = await googleSignIn.signIn();
    } catch (_) {
      if (isAndroid) {
        // Unsigned/debug Android APKs fail SHA-1 validation (ApiException: 10);
        // fall back to Supabase Chrome Custom Tab OAuth with loopback redirect.
        return signInWithLoopbackOAuth(port: loopbackPort);
      }
      rethrow;
    }

    if (googleUser == null) {
      throw const OAuthCancelledException();
    }

    final googleAuth = await googleUser.authentication;
    final accessToken = googleAuth.accessToken;
    final idToken = googleAuth.idToken;
    if (accessToken == null) {
      throw Exception('No Access Token found');
    }
    if (idToken == null) {
      throw Exception('No ID Token found');
    }

    try {
      final AuthResponse response = await _supabaseClient.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );
      _userId = response.user!.id;
      _isLoggedIn = true;
      notifyListeners();
      return _userId;
    } catch (e) {
      if (e is AuthException) {
        throw Exception('Auth error: ${e.message}');
      } else {
        throw Exception('Error: $e');
      }
    }
  }

  /// Signs in via Supabase browser OAuth while running a loopback HTTP server
  /// to intercept Supabase's `http://localhost:3000` callback on iOS.
  @visibleForTesting
  Future<String> signInWithLoopbackOAuth({int port = 3000}) async {
    cancelPendingOAuth();
    if (_activeLoopbackCleanup != null) {
      await _activeLoopbackCleanup;
    }

    final servers = <HttpServer>[];
    int boundPort = port;
    try {
      final ipv4 = await HttpServer.bind(
        InternetAddress.loopbackIPv4,
        port,
        shared: true,
      );
      servers.add(ipv4);
      boundPort = ipv4.port;
    } catch (_) {}

    if (port != 0 || servers.isEmpty) {
      try {
        final ipv6 = await HttpServer.bind(
          InternetAddress.loopbackIPv6,
          boundPort,
          shared: true,
        );
        servers.add(ipv6);
        boundPort = ipv6.port;
      } catch (_) {}
    }

    if (servers.isEmpty) {
      _errorMessage =
          'Could not start local sign-in callback listener on port $port.';
      notifyListeners();
      throw Exception(_errorMessage);
    }

    final completer = Completer<String>();
    _pendingOAuthCompleter = completer;
    var handlingLoopbackCallback = false;
    var oauthSucceeded = false;

    final StreamSubscription<AuthState> oauthAuthSub =
        _supabaseClient.auth.onAuthStateChange.listen((data) async {
      final session = data.session;
      if (!handlingLoopbackCallback &&
          (data.event == AuthChangeEvent.signedIn ||
              data.event == AuthChangeEvent.tokenRefreshed) &&
          session != null &&
          !completer.isCompleted) {
        oauthSucceeded = true;
        _isLoggedIn = true;
        _userId = session.user.id;
        _errorMessage = null;
        notifyListeners();
        await _safeCloseBrowser();
        if (!completer.isCompleted) {
          completer.complete(_userId);
        }
      }
    });

    for (final server in servers) {
      server.listen(
        (request) => _handleLoopbackRequest(
          request,
          boundPort,
          completer,
          onCallbackStart: () => handlingLoopbackCallback = true,
          onAuthSuccess: () => oauthSucceeded = true,
        ),
        onError: (_) {},
      );
    }

    final cleanupCompleter = Completer<void>();
    _activeLoopbackCleanup = cleanupCompleter.future;

    try {
      final oauth = await _supabaseClient.auth.getOAuthSignInUrl(
        provider: OAuthProvider.google,
        redirectTo: 'http://localhost:$boundPort',
      );
      unawaited(
        _launchOAuthUrl(Uri.parse(oauth.url)).then((launched) {
          if (!launched && !oauthSucceeded && !completer.isCompleted) {
            completer.completeError(const OAuthCancelledException());
          }
        }).catchError((Object error, StackTrace stack) {
          if (!oauthSucceeded && !completer.isCompleted) {
            completer.completeError(error, stack);
          }
        }),
      );

      return await completer.future.timeout(
        const Duration(minutes: 5),
        onTimeout: () {
          _errorMessage = 'Google sign-in timed out. Please try again.';
          notifyListeners();
          throw Exception(_errorMessage);
        },
      );
    } catch (e) {
      if (e is OAuthCancelledException) {
        _errorMessage = null;
      } else {
        _errorMessage ??= e is AuthException ? e.message : e.toString();
      }
      notifyListeners();
      rethrow;
    } finally {
      await oauthAuthSub.cancel();
      for (final server in servers) {
        await server.close(force: true);
      }
      if (identical(_pendingOAuthCompleter, completer)) {
        _pendingOAuthCompleter = null;
      }
      if (!cleanupCompleter.isCompleted) {
        cleanupCompleter.complete();
      }
      if (identical(_activeLoopbackCleanup, cleanupCompleter.future)) {
        _activeLoopbackCleanup = null;
      }
    }
  }

  Future<void> _handleLoopbackRequest(
    HttpRequest request,
    int boundPort,
    Completer<String> completer, {
    required VoidCallback onCallbackStart,
    required VoidCallback onAuthSuccess,
  }) async {
    final uri = request.uri;
    if (uri.path == '/favicon.ico') {
      request.response.statusCode = HttpStatus.noContent;
      await request.response.close();
      return;
    }

    final params = uri.queryParameters;
    if (params.containsKey('error') || params.containsKey('error_description')) {
      final err = params['error_description'] ??
          params['error'] ??
          'Google sign-in failed.';
      await _writeHtmlResponse(
        request.response,
        title: 'Sign-In Cancelled',
        message: 'Returning to Gather. You can close this page.',
      );
      await _safeCloseBrowser();
      if (!completer.isCompleted) {
        _errorMessage = err;
        notifyListeners();
        completer.completeError(Exception(err));
      }
      return;
    }

    if (params.containsKey('code')) {
      onCallbackStart();
      final callbackUri = Uri(
        scheme: 'http',
        host: 'localhost',
        port: boundPort,
        path: uri.path.isEmpty ? '/' : uri.path,
        queryParameters: params,
      );
      await _completeOAuthFromCallback(
        callbackUri: callbackUri,
        request: request,
        completer: completer,
        respondAsJsonText: false,
        onAuthSuccess: onAuthSuccess,
      );
      return;
    }

    if (uri.path == '/oauth-fragment') {
      final fragment = uri.query;
      if (fragment.isEmpty) {
        request.response.statusCode = HttpStatus.badRequest;
        await request.response.close();
        return;
      }
      onCallbackStart();
      final callbackUri = Uri.parse('http://localhost:$boundPort/#$fragment');
      await _completeOAuthFromCallback(
        callbackUri: callbackUri,
        request: request,
        completer: completer,
        respondAsJsonText: true,
        onAuthSuccess: onAuthSuccess,
      );
      return;
    }

    // Implicit flow fallback: extract URL #fragment client-side and forward it.
    await _writeHtmlResponse(
      request.response,
      title: 'Completing Sign-In',
      message: 'Completing your Gather sign-in...',
      inlineScript: '''
(function () {
  var hash = window.location.hash ? window.location.hash.substring(1) : '';
  if (!hash) return;
  fetch('/oauth-fragment?' + hash)
    .then(function (r) {
      var el = document.getElementById('msg');
      if (el) {
        el.textContent = r.ok
          ? 'Signed in to Gather! Returning to the app...'
          : 'Could not complete sign-in. Please return to Gather.';
      }
      if (r.ok) {
        setTimeout(function () {
          window.location.href = 'com.equinoct.gatherapp://login-callback/';
        }, 120);
      }
    })
    .catch(function () {});
})();
''',
    );
  }

  Future<void> _completeOAuthFromCallback({
    required Uri callbackUri,
    required HttpRequest request,
    required Completer<String> completer,
    required bool respondAsJsonText,
    required VoidCallback onAuthSuccess,
  }) async {
    try {
      final response = await _supabaseClient.auth.getSessionFromUrl(callbackUri);
      onAuthSuccess();
      _userId = response.session.user.id;
      _isLoggedIn = true;
      _errorMessage = null;
      notifyListeners();

      if (respondAsJsonText) {
        request.response
          ..statusCode = HttpStatus.ok
          ..headers.contentType = ContentType.text
          ..write('ok');
        await request.response.close();
      } else {
        await _writeHtmlResponse(
          request.response,
          title: 'Signed In',
          message: 'Signed in to Gather! Returning to the app...',
          inlineScript: '''
setTimeout(function () {
  window.location.href = 'com.equinoct.gatherapp://login-callback/';
}, 120);
''',
        );
      }
      await _safeCloseBrowser();
      if (!completer.isCompleted) {
        completer.complete(_userId);
      }
    } catch (e) {
      final msg = e is AuthException ? e.message : e.toString();
      if (respondAsJsonText) {
        request.response.statusCode = HttpStatus.badRequest;
        await request.response.close();
      } else {
        await _writeHtmlResponse(
          request.response,
          title: 'Sign-In Failed',
          message: 'Could not complete Google sign-in. Returning to Gather...',
        );
      }
      await _safeCloseBrowser();
      if (!completer.isCompleted) {
        _errorMessage = msg;
        notifyListeners();
        completer.completeError(Exception(msg));
      }
    }
  }

  Future<void> _writeHtmlResponse(
    HttpResponse response, {
    required String title,
    required String message,
    String inlineScript = '',
  }) async {
    final escapedTitle = const HtmlEscape().convert(title);
    final escapedMessage = const HtmlEscape().convert(message);
    response
      ..statusCode = HttpStatus.ok
      ..headers.contentType = ContentType.html
      ..write('''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>$escapedTitle</title>
  <style>
    body { font-family: -apple-system, BlinkMacSystemFont, sans-serif; background: #F4F7FB; color: #0F172A; display: flex; align-items: center; justify-content: center; min-height: 100vh; margin: 0; padding: 24px; }
    .card { background: #fff; border-radius: 16px; padding: 28px; max-width: 380px; width: 100%; text-align: center; box-shadow: 0 8px 30px rgba(15, 23, 42, 0.08); }
    h2 { margin: 0 0 12px; color: #0B5ED7; font-size: 20px; }
    p { margin: 0 0 20px; color: #475569; font-size: 15px; line-height: 1.5; }
    a { display: inline-block; background: #0B5ED7; color: #fff; text-decoration: none; padding: 12px 20px; border-radius: 10px; font-weight: 600; }
  </style>
</head>
<body>
  <div class="card">
    <h2>$escapedTitle</h2>
    <p id="msg">$escapedMessage</p>
    <a href="com.equinoct.gatherapp://login-callback/">Return to Gather</a>
  </div>
  ${inlineScript.isNotEmpty ? '<script>$inlineScript</script>' : ''}
</body>
</html>
''');
    await response.close();
  }

  Future<void> _safeCloseBrowser() async {
    try {
      await _closeInAppBrowser();
    } catch (_) {
      // Ignore if Safari view controller was already dismissed.
    }
  }

  Future<void> signOut() async {
    await _supabaseClient.auth.signOut();
    _isLoggedIn = false;
    _userId = '';
    _errorMessage = null;
    notifyListeners();
  }

  void updateOtpValue(String otp) {
    _otpValue = otp;
    notifyListeners();
  }

  @override
  void dispose() {
    cancelPendingOAuth();
    _authSubscription?.cancel();
    super.dispose();
  }
}
