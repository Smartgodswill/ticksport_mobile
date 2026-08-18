import 'package:flutter_test/flutter_test.dart';

import 'package:universal_ads/universal_ads.dart';

void main() {
  test('ad providers exist', () {
    expect(AdProvider.values.length, 2);
    expect(AdProvider.admob.name, 'admob');
    expect(AdProvider.unity.name, 'unity');
  });
}
