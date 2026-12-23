import '../contracts/oauth_transaction_store.dart';

/// Non-Web implementation. Transaction data is kept in memory.
OAuthTransactionStore createOAuthTransactionStore() {
  return MemoryOAuthTransactionStore();
}
