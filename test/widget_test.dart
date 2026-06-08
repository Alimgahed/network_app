import 'package:flutter_test/flutter_test.dart';
import 'package:network_app/core/constants/app_constants.dart';

void main() {
  test('app constants are defined', () {
    expect(AppConstants.appName, isNotEmpty);
    expect(AppConstants.minPingIntervalSeconds, greaterThan(0));
  });
}
