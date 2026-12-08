import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';

class PinHash { const PinHash(this.salt,this.verifier); final String salt,verifier; }
class PinHasher {
  static const iterations = 120000;
  static PinHash derive(String pin, {String? salt}) {
    final saltBytes = salt == null ? _randomBytes(16) : Uint8List.fromList(List<int>.from(_hexDecode(salt)));
    final password = Uint8List.fromList(pin.codeUnits);
    final derived = _pbkdf2(password, saltBytes, iterations, 32);
    return PinHash(_hex(saltBytes), _hex(derived));
  }
  static bool verify(String pin, String salt, String expected) { final actual=derive(pin,salt: salt).verifier; if(actual.length!=expected.length)return false; var diff=0;for(var i=0;i<actual.length;i++){diff|=actual.codeUnitAt(i)^expected.codeUnitAt(i);}return diff==0; }
  static Uint8List _pbkdf2(Uint8List password, Uint8List salt, int rounds, int length) { final output=Uint8List(length);var offset=0;var block=1;while(offset<length){final input=Uint8List(salt.length+4)..setAll(0,salt)..setAll(salt.length,[block>>24,(block>>16)&255,(block>>8)&255,block&255]);var u=Uint8List.fromList(Hmac(sha256,password).convert(input).bytes);final t=Uint8List.fromList(u);for(var i=1;i<rounds;i++){u=Uint8List.fromList(Hmac(sha256,password).convert(u).bytes);for(var j=0;j<t.length;j++)t[j]^=u[j];}final take=min(t.length,length-offset);output.setRange(offset,offset+take,t);offset+=take;block++;}return output; }
  static Uint8List _randomBytes(int length){final r=Random.secure();return Uint8List.fromList(List.generate(length,(_)=>r.nextInt(256)));}
  static String _hex(List<int> bytes)=>bytes.map((b)=>b.toRadixString(16).padLeft(2,'0')).join();
  static List<int> _hexDecode(String value)=>[for(var i=0;i<value.length;i+=2)int.parse(value.substring(i,i+2),radix:16)];
}
