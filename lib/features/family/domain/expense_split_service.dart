class ExpenseShare {
  const ExpenseShare({required this.memberId, required this.amountMinor});
  final String memberId;
  final int amountMinor;
}

class ExpenseSplitService {
  const ExpenseSplitService();

  List<ExpenseShare> equal({required int totalMinor, required List<String> memberIds}) {
    if (totalMinor <= 0) throw ArgumentError.value(totalMinor, 'totalMinor', 'must be positive');
    if (memberIds.isEmpty) throw ArgumentError.value(memberIds, 'memberIds', 'must not be empty');
    if (memberIds.toSet().length != memberIds.length) throw ArgumentError.value(memberIds, 'memberIds', 'must be unique');
    final base = totalMinor ~/ memberIds.length;
    final remainder = totalMinor % memberIds.length;
    return [for (var i = 0; i < memberIds.length; i++) ExpenseShare(memberId: memberIds[i], amountMinor: base + (i < remainder ? 1 : 0))];
  }

  List<ExpenseShare> percentage({required int totalMinor, required Map<String, int> weights}) {
    if (totalMinor <= 0 || weights.isEmpty || weights.values.any((value) => value <= 0)) throw ArgumentError('total and weights must be positive');
    final totalWeight = weights.values.fold<int>(0, (sum, value) => sum + value);
    final result = <ExpenseShare>[];
    var assigned = 0;
    final entries = weights.entries.toList();
    for (var i = 0; i < entries.length; i++) {
      final amount = i == entries.length - 1 ? totalMinor - assigned : totalMinor * entries[i].value ~/ totalWeight;
      assigned += amount;
      result.add(ExpenseShare(memberId: entries[i].key, amountMinor: amount));
    }
    return result;
  }
}
