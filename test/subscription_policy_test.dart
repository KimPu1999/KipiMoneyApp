import 'package:flutter_test/flutter_test.dart';
import 'package:kipi_money/features/subscription/domain/subscription_models.dart';
import 'package:kipi_money/features/subscription/domain/subscription_policy.dart';

void main() {
  test('defaults to the free plan without granting premium access', () {
    const snapshot = EntitlementSnapshot();
    expect(snapshot.plan, SubscriptionPlan.free);
    expect(snapshot.isPremium, isFalse);
    expect(snapshot.allows(PremiumFeature.cloudSync), isFalse);
  });

  test('production purchases stay disabled until catalog mappings are valid', () {
    const policy = SubscriptionPolicy();
    expect(policy.canShowPurchaseOptions(), isFalse);
    expect(policy.purchaseSafetyMessage(), contains('not enabled'));
    expect(const StoreProductConfig(productId: 'bad id', basePlanId: 'monthly').isValid, isFalse);
  });
}
