import 'package:flutter_test/flutter_test.dart';
import 'package:kipi_money/features/sync/domain/sync_models.dart';

void main() {
  test('accepts HTTPS endpoints and local development hosts', () {
    expect(const SyncEndpointConfig('https://api.example.com').validationError, isNull);
    expect(const SyncEndpointConfig('http://localhost:8080').validationError, isNull);
  });

  test('rejects unsafe remote endpoints', () {
    expect(const SyncEndpointConfig('http://api.example.com').validationError, isNotNull);
    expect(const SyncEndpointConfig('').validationError, isNotNull);
  });
}
