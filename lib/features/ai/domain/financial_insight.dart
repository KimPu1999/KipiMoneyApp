enum InsightType { spendingIncreased, spendingDecreased, budgetApproaching, budgetExceeded, positiveCashFlow, negativeCashFlow, savingProgress, savingAtRisk, largeExpense, duplicateCandidate, insufficientHistory, forecast }

enum InsightSeverity { informational, attention, warning }

class FinancialEvidenceReference {
  const FinancialEvidenceReference({required this.id, required this.label});
  final String id, label;
}

class FinancialInsight {
  const FinancialInsight({required this.id, required this.type, required this.severity, required this.title, required this.explanation, required this.action, required this.generatedAt, required this.sourceRevision, required this.evidence});
  final String id, title, explanation, action, sourceRevision;
  final InsightType type;
  final InsightSeverity severity;
  final DateTime generatedAt;
  final List<FinancialEvidenceReference> evidence;
}

class FinancialDataSnapshot {
  const FinancialDataSnapshot({required this.id, required this.currency, required this.start, required this.end, required this.calculatedAt, required this.sourceRevision, required this.incomeMinor, required this.expenseMinor, required this.refundMinor, required this.transactionCount, this.previousExpenseMinor, this.budgetLimitMinor, this.savingsCurrentMinor, this.savingsTargetMinor, this.largeExpenseThresholdMinor, this.obligationCount = 0, this.duplicateCandidateCount = 0});
  final String id, currency, sourceRevision;
  final DateTime start, end, calculatedAt;
  final int incomeMinor, expenseMinor, refundMinor, transactionCount, obligationCount, duplicateCandidateCount;
  final int? previousExpenseMinor, budgetLimitMinor, savingsCurrentMinor, savingsTargetMinor, largeExpenseThresholdMinor;
  int get netExpenseMinor => expenseMinor - refundMinor;
  int get netCashFlowMinor => incomeMinor + refundMinor - expenseMinor;
}
