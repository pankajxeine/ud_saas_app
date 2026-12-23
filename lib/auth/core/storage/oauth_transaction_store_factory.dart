import '../contracts/oauth_transaction_store.dart';
import 'oauth_transaction_store_factory_stub.dart'
    if (dart.library.js_interop) 'oauth_transaction_store_factory_web.dart'
    as platform;

/// Creates the transaction store for the current platform.
///
/// Web uses tab-scoped sessionStorage. Native platforms use an in-memory store.
OAuthTransactionStore createOAuthTransactionStore() {
  return platform.createOAuthTransactionStore();
}
