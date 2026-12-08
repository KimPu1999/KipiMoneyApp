enum SubscriptionPlan { free, premiumMonthly, premiumYearly }

enum SubscriptionState { free, pendingVerification, active, gracePeriod, paused, expired, revoked }

enum PremiumFeature { cloudSync, encryptedCloudBackup, additionalCloudStorage, multiDeviceSync, advancedReports, customReports, advancedAnalytics, dashboardCustomization, aiSpendingInsights, receiptScanner, familyFinance }

class StoreProductConfig {
  const StoreProductConfig({required this.productId, required this.basePlanId, this.offerId});
  final String productId;
  final String basePlanId;
  final String? offerId;

  bool get isValid => _part(productId) && _part(basePlanId) && (offerId == null || _part(offerId!));
  static bool _part(String value) => RegExp(r'^[a-z0-9][a-z0-9._-]{0,39}$').hasMatch(value);
}

class SubscriptionCatalog {
  const SubscriptionCatalog({this.monthly, this.yearly, this.productionEnabled = false});
  final StoreProductConfig? monthly;
  final StoreProductConfig? yearly;
  final bool productionEnabled;

  bool get isValid => !productionEnabled || (monthly?.isValid == true && yearly?.isValid == true);
  String? get validationError {
    if (!productionEnabled) return null;
    if (!isValid) return 'Production billing requires valid monthly and yearly store mappings.';
    return null;
  }
}

class EntitlementSnapshot {
  const EntitlementSnapshot({this.plan = SubscriptionPlan.free, this.state = SubscriptionState.free, this.expiresAt, this.verifiedAt});
  final SubscriptionPlan plan;
  final SubscriptionState state;
  final DateTime? expiresAt;
  final DateTime? verifiedAt;

  bool get isPremium => (state == SubscriptionState.active || state == SubscriptionState.gracePeriod) && plan != SubscriptionPlan.free;
  bool allows(PremiumFeature feature) => !isPremium ? false : const {PremiumFeature.cloudSync, PremiumFeature.encryptedCloudBackup, PremiumFeature.additionalCloudStorage, PremiumFeature.multiDeviceSync, PremiumFeature.advancedReports, PremiumFeature.customReports, PremiumFeature.advancedAnalytics, PremiumFeature.dashboardCustomization}.contains(feature);
}
