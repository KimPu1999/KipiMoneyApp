import 'financial_insight.dart';

class OfflineInsightEngine {
  const OfflineInsightEngine();

  List<FinancialInsight> generate(FinancialDataSnapshot snapshot) {
    final now = snapshot.calculatedAt;
    final result = <FinancialInsight>[];
    if (snapshot.transactionCount < 3) {
      result.add(_insight(snapshot, 'insufficient_history', InsightType.insufficientHistory, InsightSeverity.informational, 'More history is needed', 'Record at least a few more transactions before relying on spending patterns.', 'Keep recording confirmed transactions.'));
    }
    if (snapshot.netCashFlowMinor > 0) result.add(_insight(snapshot, 'positive_cash_flow', InsightType.positiveCashFlow, InsightSeverity.informational, 'Positive recorded cash flow', 'Recorded income is higher than recorded expenses for this period.', 'Consider directing part of the surplus toward a current saving goal.'));
    if (snapshot.netCashFlowMinor < 0) result.add(_insight(snapshot, 'negative_cash_flow', InsightType.negativeCashFlow, InsightSeverity.attention, 'Expenses exceed recorded income', 'Recorded expenses are higher than recorded income for this period.', 'Review the expense breakdown before making changes.'));
    final previous = snapshot.previousExpenseMinor;
    if (previous != null && previous > 0) {
      final change = snapshot.netExpenseMinor - previous;
      final threshold = previous ~/ 10;
      if (change > threshold) result.add(_insight(snapshot, 'spending_increased', InsightType.spendingIncreased, InsightSeverity.attention, 'Spending increased', 'Net recorded expenses are ${_percent(change.abs(), previous)}% higher than the comparison period.', 'Review the largest expense categories.'));
      if (change < -threshold) result.add(_insight(snapshot, 'spending_decreased', InsightType.spendingDecreased, InsightSeverity.informational, 'Spending decreased', 'Net recorded expenses are ${_percent(change.abs(), previous)}% lower than the comparison period.', 'Review what changed and keep the habits that helped.'));
    }
    final budget = snapshot.budgetLimitMinor;
    if (budget != null && budget > 0) {
      if (snapshot.netExpenseMinor > budget) result.add(_insight(snapshot, 'budget_exceeded', InsightType.budgetExceeded, InsightSeverity.warning, 'Budget exceeded', 'Net recorded expenses are above the configured budget limit.', 'Review transactions and update the plan if the limit no longer fits.'));
      else if (snapshot.netExpenseMinor * 100 >= budget * 80) result.add(_insight(snapshot, 'budget_approaching', InsightType.budgetApproaching, InsightSeverity.attention, 'Budget approaching its limit', 'Net recorded expenses have reached at least 80% of the configured budget.', 'Review remaining planned spending for this period.'));
    }
    final target = snapshot.savingsTargetMinor;
    final saved = snapshot.savingsCurrentMinor;
    if (target != null && target > 0 && saved != null) {
      final progress = saved * 100 ~/ target;
      result.add(_insight(snapshot, 'saving_progress', InsightType.savingProgress, InsightSeverity.informational, 'Saving goal progress', 'The recorded allocation is at $progress% of the target.', 'Review the goal timeline and next contribution.'));
    }
    final large = snapshot.largeExpenseThresholdMinor;
    if (large != null && snapshot.expenseMinor >= large) result.add(_insight(snapshot, 'large_expense', InsightType.largeExpense, InsightSeverity.attention, 'Large recorded expense', 'The period includes an expense at or above your review threshold.', 'Confirm that the transaction is expected and correctly categorized.'));
    if (snapshot.obligationCount > 0) result.add(_insight(snapshot, 'upcoming_obligations', InsightType.forecast, InsightSeverity.attention, 'Upcoming obligations', '${snapshot.obligationCount} expected obligation(s) are recorded for review.', 'Review due dates; expected obligations are not counted as paid expenses.'));
    if (snapshot.duplicateCandidateCount > 0) result.add(_insight(snapshot, 'duplicate_candidates', InsightType.duplicateCandidate, InsightSeverity.warning, 'Possible duplicate transactions', '${snapshot.duplicateCandidateCount} possible duplicate pair(s) need review.', 'Compare the candidate records before deleting anything.'));
    return result;
  }

  FinancialInsight _insight(FinancialDataSnapshot s, String id, InsightType type, InsightSeverity severity, String title, String explanation, String action) => FinancialInsight(id: id, type: type, severity: severity, title: title, explanation: explanation, action: action, generatedAt: s.calculatedAt, sourceRevision: s.sourceRevision, evidence: [FinancialEvidenceReference(id: s.id, label: '${s.currency} · ${s.start.toIso8601String()}–${s.end.toIso8601String()}')]);
  int _percent(int value, int base) => value * 100 ~/ base;
}
