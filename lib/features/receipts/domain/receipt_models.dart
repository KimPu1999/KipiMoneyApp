enum ReceiptProcessingStatus { draft, validating, recognized, needsReview, confirmed, failed, discarded }

enum ReceiptExtractionProvenance { userEntered, offlineOcr, onlineOcr, userConfirmed }

class ReceiptExtractedField<T> {
  const ReceiptExtractedField({required this.originalText, required this.value, required this.provenance, this.confidence, this.page = 0});
  final String originalText;
  final T? value;
  final ReceiptExtractionProvenance provenance;
  final double? confidence;
  final int page;
}

class ReceiptLineItem {
  const ReceiptLineItem({required this.description, this.quantity, this.amountMinor});
  final ReceiptExtractedField<String> description;
  final ReceiptExtractedField<num>? quantity;
  final ReceiptExtractedField<int>? amountMinor;
}

class ReceiptDraft {
  const ReceiptDraft({required this.id, required this.status, required this.createdAt, required this.ocrText, this.merchant, this.currency, this.totalMinor, this.date, this.items = const [], this.warning});
  final String id, ocrText;
  final ReceiptProcessingStatus status;
  final DateTime createdAt;
  final ReceiptExtractedField<String>? merchant;
  final ReceiptExtractedField<String>? currency;
  final ReceiptExtractedField<int>? totalMinor;
  final ReceiptExtractedField<DateTime>? date;
  final List<ReceiptLineItem> items;
  final String? warning;
}

class ReceiptQualityResult {
  const ReceiptQualityResult({required this.acceptable, required this.score, required this.messages});
  final bool acceptable;
  final int score;
  final List<String> messages;
}
