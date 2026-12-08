import 'subscription_models.dart';

class SubscriptionPolicy {
  const SubscriptionPolicy({this.catalog = const SubscriptionCatalog()});
  final SubscriptionCatalog catalog;

  EntitlementSnapshot initialSnapshot() => const EntitlementSnapshot();

  bool canShowPurchaseOptions() => catalog.productionEnabled && catalog.isValid;

  String? purchaseSafetyMessage() {
    if (!catalog.productionEnabled) return 'Purchases are not enabled until the verified Play Console and server catalog are configured.';
    return catalog.validationError;
  }
}
