import 'package:flutter_test/flutter_test.dart';
import 'package:kipi_money/features/receipts/domain/receipt_models.dart';
import 'package:kipi_money/features/receipts/domain/receipt_text_parser.dart';

void main() {
  const parser = ReceiptTextParser();

  test('extracts reviewable receipt fields without creating a transaction', () {
    final draft = parser.parse(id: 'r1', ocrText: 'Kipi Cafe\nDate: 2026-12-08\nTotal MMK ၁၂,၅၀၀');
    expect(draft.merchant?.value, 'Kipi Cafe');
    expect(draft.currency?.value, 'MMK');
    expect(draft.totalMinor?.value, 12500);
    expect(draft.date?.value, DateTime(2026, 12, 8));
    expect(draft.status, ReceiptProcessingStatus.recognized);
  });

  test('requires review when a total is not found', () {
    final draft = parser.parse(id: 'r2', ocrText: 'Store\nThank you');
    expect(draft.status, ReceiptProcessingStatus.needsReview);
    expect(draft.warning, isNotNull);
  });

  test('quality assessment is bounded and explainable', () {
    final result = parser.assessText('Store\nTotal MMK 1000\n2026-12-08');
    expect(result.score, 100);
    expect(result.acceptable, isTrue);
  });
}
