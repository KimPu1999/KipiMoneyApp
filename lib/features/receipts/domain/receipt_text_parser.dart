import 'receipt_models.dart';

class ReceiptTextParser {
  const ReceiptTextParser();

  ReceiptDraft parse({required String id, required String ocrText, DateTime? createdAt}) {
    final normalized = _normalizeDigits(ocrText);
    final lines = normalized.split(RegExp(r'\r?\n')).map((line) => line.trim()).where((line) => line.isNotEmpty).toList();
    final merchantLine = lines.isEmpty ? null : lines.first;
    final merchant = merchantLine == null ? null : ReceiptExtractedField<String>(originalText: merchantLine, value: merchantLine, provenance: ReceiptExtractionProvenance.offlineOcr);
    final currencyCode = _currency(normalized);
    final currency = currencyCode == null ? null : ReceiptExtractedField<String>(originalText: currencyCode, value: currencyCode, provenance: ReceiptExtractionProvenance.offlineOcr);
    final amount = _amount(lines, normalized, currencyCode);
    final date = _date(normalized);
    final warning = amount == null ? 'Total could not be verified. Review the receipt and enter the amount manually.' : null;
    return ReceiptDraft(id: id, status: amount == null ? ReceiptProcessingStatus.needsReview : ReceiptProcessingStatus.recognized, createdAt: createdAt ?? DateTime.now(), ocrText: ocrText, merchant: merchant, currency: currency, totalMinor: amount, date: date, warning: warning);
  }

  ReceiptQualityResult assessText(String text) {
    final value = text.trim();
    final messages = <String>[];
    var score = 0;
    if (value.length >= 20) score += 40; else messages.add('Not enough recognized text.');
    if (RegExp(r'\d').hasMatch(_normalizeDigits(value))) score += 30; else messages.add('No numeric content was recognized.');
    if (RegExp(r'total|amount|sum|စုစုပေါင်း', caseSensitive: false).hasMatch(value)) score += 30; else messages.add('A total label was not recognized.');
    return ReceiptQualityResult(acceptable: score >= 70, score: score, messages: messages);
  }

  ReceiptExtractedField<int>? _amount(List<String> lines, String text, String? currency) {
    final candidates = <String>[];
    for (final line in lines.reversed) { if (RegExp(r'total|amount|grand|စုစုပေါင်း|ကျသင့်', caseSensitive: false).hasMatch(line)) candidates.add(line); }
    if (candidates.isEmpty) candidates.addAll(lines.reversed);
    for (final line in candidates) {
      final matches = RegExp(r'(?:[A-Z]{3}\s*)?([0-9][0-9,]*(?:\.\d{1,2})?)').allMatches(line).toList();
      if (matches.isNotEmpty) { final raw = matches.last.group(1)!; final value = _minor(raw, currency); if (value != null) return ReceiptExtractedField<int>(originalText: line, value: value, provenance: ReceiptExtractionProvenance.offlineOcr); }
    }
    return null;
  }

  ReceiptExtractedField<DateTime>? _date(String text) {
    final match = RegExp(r'\b(20\d{2})[-/.](\d{1,2})[-/.](\d{1,2})\b').firstMatch(text);
    if (match == null) return null;
    final date = DateTime.tryParse('${match.group(1)}-${match.group(2)!.padLeft(2, '0')}-${match.group(3)!.padLeft(2, '0')}');
    return date == null ? null : ReceiptExtractedField<DateTime>(originalText: match.group(0)!, value: date, provenance: ReceiptExtractionProvenance.offlineOcr);
  }

  String? _currency(String text) { if (text.contains('MMK') || text.contains('ကျပ်') || text.contains('Ks')) return 'MMK'; if (text.contains('USD') || text.contains(r'$')) return 'USD'; if (text.contains('EUR') || text.contains('€')) return 'EUR'; return null; }
  int? _minor(String raw, String? currency) { final value = double.tryParse(raw.replaceAll(',', '')); if (value == null) return null; final digits = currency == 'MMK' || currency == null ? 0 : 2; return (value * (digits == 0 ? 1 : 100)).round(); }
  String _normalizeDigits(String input) { const mm = {'၀':'0','၁':'1','၂':'2','၃':'3','၄':'4','၅':'5','၆':'6','၇':'7','၈':'8','၉':'9'}; return input.split('').map((char) => mm[char] ?? char).join(); }
}
