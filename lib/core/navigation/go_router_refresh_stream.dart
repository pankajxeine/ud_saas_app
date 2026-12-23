import 'dart:async';
import 'package:flutter/foundation.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(
    Stream<dynamic> stream, {
    Duration refreshInterval = const Duration(seconds: 30),
  }) {
    _subscription = stream.listen((_) => notifyListeners());
    _timer = Timer.periodic(refreshInterval, (_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;
  late final Timer _timer;

  @override
  void dispose() {
    _subscription.cancel();
    _timer.cancel();
    super.dispose();
  }
}
