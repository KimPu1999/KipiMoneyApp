import 'package:flutter_test/flutter_test.dart';
import 'package:kipi_money/features/family/domain/expense_split_service.dart';
import 'package:kipi_money/features/family/domain/family_models.dart';

void main() {
  test('equal split allocates every minor unit exactly once', () {
    final shares = const ExpenseSplitService().equal(totalMinor: 100, memberIds: ['a', 'b', 'c']);
    expect(shares.map((share) => share.amountMinor).toList(), [34, 33, 33]);
    expect(shares.fold<int>(0, (sum, share) => sum + share.amountMinor), 100);
  });

  test('weighted split assigns the remainder to the final participant', () {
    final shares = const ExpenseSplitService().percentage(totalMinor: 101, weights: {'a': 1, 'b': 2});
    expect(shares.fold<int>(0, (sum, share) => sum + share.amountMinor), 101);
    expect(shares.last.amountMinor, 68);
  });

  test('viewer cannot mutate family records', () {
    const policy = FamilyPermissionPolicy();
    expect(policy.allows(FamilyRole.viewer, FamilyPermission.viewReports), isTrue);
    expect(policy.allows(FamilyRole.viewer, FamilyPermission.createTransactions), isFalse);
    expect(policy.allows(FamilyRole.owner, FamilyPermission.manageMembers), isTrue);
  });
}
