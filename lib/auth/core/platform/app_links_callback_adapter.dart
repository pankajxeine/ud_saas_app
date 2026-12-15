import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:url_launcher/url_launcher.dart';
import '../contracts/browser_adapter.dart';

class AppLinksCallbackAdapter implements BrowserAuthAdapter {
  AppLinksCallbackAdapter({AppLinks? appLinks})
    : _links = appLinks ?? AppLinks();
  final AppLinks _links;
  @override
  Future<Uri> authorize(Uri authUri, String redirectUri) async {
    final expected = Uri.parse(redirectUri);
    final c = Completer<Uri>();
    late StreamSubscription<Uri> sub;
    sub = _links.uriLinkStream.listen(
      (u) {
        if (u.scheme == expected.scheme &&
            u.host == expected.host &&
            u.path == expected.path &&
            !c.isCompleted)
          c.complete(u);
      },
      onError: (Object e, StackTrace s) {
        if (!c.isCompleted) c.completeError(e, s);
      },
    );
    try {
      await launchUrl(authUri, mode: LaunchMode.externalApplication);
      return await c.future.timeout(const Duration(minutes: 5));
    } finally {
      await sub.cancel();
    }
  }

  @override
  Future<void> openExternal(Uri uri) async {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
