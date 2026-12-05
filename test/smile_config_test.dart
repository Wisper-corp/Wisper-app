// Checks the parsing _initSmileID does, against the real config file and
// against the shapes that crashed App Review.
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

({String partnerId, String authToken, String prod, String sandbox})? readConfig(
  String raw,
) {
  final json = jsonDecode(raw) as Map<String, dynamic>;
  final partnerId = (json['partner_id'] ?? '').toString();
  final authToken = (json['auth_token'] ?? '').toString();
  final prod = (json['production_lambda_url'] ?? '').toString();
  final sandbox = (json['test_lambda_url'] ?? '').toString();
  if (partnerId.isEmpty ||
      authToken.isEmpty ||
      prod.isEmpty ||
      sandbox.isEmpty) {
    return null;
  }
  return (
    partnerId: partnerId,
    authToken: authToken,
    prod: prod,
    sandbox: sandbox,
  );
}

void main() {
  test('the real smile_config.json yields all four values', () {
    final f = File('assets/smile_config.json');
    expect(f.existsSync(), isTrue, reason: 'assets/smile_config.json missing');
    final c = readConfig(f.readAsStringSync());
    expect(c, isNotNull);
    expect(c!.partnerId, isNotEmpty);
    expect(c.authToken, isNotEmpty);
    expect(c.prod, startsWith('http'));
    expect(c.sandbox, isNotEmpty);
  });

  test('a config missing a key returns null instead of throwing', () {
    final c = readConfig('{"partner_id":"1","auth_token":"x"}');
    expect(c, isNull);
  });

  test('an empty value is treated as missing', () {
    final c = readConfig(
      '{"partner_id":"1","auth_token":"","production_lambda_url":"a",'
      '"test_lambda_url":"b"}',
    );
    expect(c, isNull);
  });

  test('malformed JSON throws, and the caller catches it', () {
    expect(() => readConfig('not json'), throwsFormatException);
  });
}
