import '../config/local_storage.dart';

/// Resolves the active application for pages that may not have loaded state yet.
class ApplicationContext {
  const ApplicationContext._();

  static Future<String?> applicationId({String? stateApplicationId}) async {
    if (stateApplicationId != null && stateApplicationId.isNotEmpty) {
      return stateApplicationId;
    }

    final storedId = await AppLocalStorage().read(
      StorageKeys.selectedApplicationId.name,
    );
    return storedId is String && storedId.isNotEmpty ? storedId : null;
  }
}
