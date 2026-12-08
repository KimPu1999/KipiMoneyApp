class FinancialForecast {
  const FinancialForecast({required this.currency, required this.projectedExpenseMinor, required this.method, required this.periodsUsed, required this.explanation});
  final String currency, method, explanation;
  final int projectedExpenseMinor, periodsUsed;
}

class ForecastingService {
  const ForecastingService();

  FinancialForecast monthlyExpenseAverage({required String currency, required List<int> completedMonthlyExpenses}) {
    if (completedMonthlyExpenses.isEmpty) return FinancialForecast(currency: currency, projectedExpenseMinor: 0, method: 'unavailable', periodsUsed: 0, explanation: 'A forecast is unavailable until a completed period exists.');
    final total = completedMonthlyExpenses.fold<int>(0, (sum, value) => sum + value);
    return FinancialForecast(currency: currency, projectedExpenseMinor: total ~/ completedMonthlyExpenses.length, method: 'historical_average', periodsUsed: completedMonthlyExpenses.length, explanation: 'Projection uses the arithmetic average of completed periods and is not an actual transaction.');
  }
}
