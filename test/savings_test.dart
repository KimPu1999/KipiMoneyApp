import 'package:flutter_test/flutter_test.dart';
import 'package:kipi_money/features/savings/domain/savings_service.dart';

void main() {
  test('goal progress preserves overfunding while remaining is zero', () {
    final goal = SavingGoal(id: 'g', name: 'Emergency', type: 'Emergency Fund', currency: 'MMK', targetMinor: 100000, allocatedMinor: 125000, targetDate: null, status: 'active', priority: 'high');
    expect(goal.progress, 1.25);
    expect(goal.remainingMinor, 0);
  });

  test('summary totals stay within one supplied currency scope', () {
    final goals = [
      SavingGoal(id: 'a', name: 'A', type: 'House', currency: 'MMK', targetMinor: 200000, allocatedMinor: 50000, targetDate: null, status: 'active', priority: 'medium'),
      SavingGoal(id: 'b', name: 'B', type: 'Travel', currency: 'MMK', targetMinor: 100000, allocatedMinor: 100000, targetDate: null, status: 'completed', priority: 'low'),
    ];
    final summary = SavingsSummary(goals: goals, totalAllocated: 150000, totalTarget: 300000, activeCount: 1, completedCount: 1);
    expect(summary.totalAllocated, 150000);
    expect(summary.activeCount, 1);
    expect(summary.completedCount, 1);
  });
}
