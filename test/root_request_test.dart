import 'package:flutter_test/flutter_test.dart';
import 'package:super_countdown/services/root_request.dart';

void main() {
  test('root request completes without throwing when su is unavailable', () async {
    await expectLater(requestMagiskRoot(), completes);
  });
}
