import '../contracts/oauth_transaction_store.dart';
import 'web_oauth_transaction_store.dart';

/// Web implementation. Transaction data is kept in tab-scoped sessionStorage.
OAuthTransactionStore createOAuthTransactionStore() {
  return WebSessionOAuthTransactionStore();
}
