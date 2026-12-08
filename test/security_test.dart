import 'package:flutter_test/flutter_test.dart';
import 'package:kipi_money/core/security/pin_hasher.dart';
import 'package:kipi_money/core/security/pin_policy.dart';

void main() {
  test('rejects weak PINs', () {
    expect(PinPolicy.validate('111111'), isNotNull);
    expect(PinPolicy.validate('123456'), isNotNull);
    expect(PinPolicy.validate('1234'), isNotNull);
    expect(PinPolicy.validate('482917'), isNull);
  });
  test('derives and verifies a salted PIN without storing plaintext', () {
    final hash = PinHasher.derive('482917');
    expect(hash.salt.length, 32);
    expect(hash.verifier.length, 64);
    expect(PinHasher.verify('482917', hash.salt, hash.verifier), isTrue);
    expect(PinHasher.verify('482918', hash.salt, hash.verifier), isFalse);
  });
}
