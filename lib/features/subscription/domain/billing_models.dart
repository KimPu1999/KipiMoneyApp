import 'subscription_models.dart';

enum PurchaseResultStatus { pending, verificationRequired, verified, cancelled, rejected, unavailable }

class BillingProduct {
  const BillingProduct({required this.plan, required this.productId, required this.basePlanId, required this.localizedPrice, required this.billingPeriod, this.offerId, this.trialDescription});
  final SubscriptionPlan plan;
  final String productId;
  final String basePlanId;
  final String localizedPrice;
  final String billingPeriod;
  final String? offerId;
  final String? trialDescription;
}

class PurchaseIntent {
  const PurchaseIntent({required this.clientOperationId, required this.plan, required this.productId, required this.basePlanId, this.offerId});
  final String clientOperationId;
  final SubscriptionPlan plan;
  final String productId;
  final String basePlanId;
  final String? offerId;
}

class PurchaseResult {
  const PurchaseResult({required this.status, this.message, this.entitlement});
  final PurchaseResultStatus status;
  final String? message;
  final EntitlementSnapshot? entitlement;
}
