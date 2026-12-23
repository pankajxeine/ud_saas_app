import 'package:url_launcher/url_launcher.dart';

import '../contracts/browser_adapter.dart';

class BrowserRedirectStarted implements Exception {
  const BrowserRedirectStarted();
}

class WebRedirectAuthAdapter implements BrowserAuthAdapter {
  @override
  Future<Uri> authorize(Uri uri, String redirectUri) async {
    final launched = await launchUrl(uri, webOnlyWindowName: '_self');

    if (!launched) {
      throw StateError('Unable to open the Auth Service.');
    }

    // The browser will load /auth/callback as a new Flutter page.
    throw const BrowserRedirectStarted();
  }

  @override
  Future<void> openExternal(Uri uri) async {
    await launchUrl(uri);
  }
}

class WebCallbackHandler {
  Uri get currentUri => Uri.base;
  String? get code => currentUri.queryParameters['code'];
  String? get state => currentUri.queryParameters['state'];
  String? get error => currentUri.queryParameters['error'];
}
