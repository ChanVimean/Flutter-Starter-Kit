import 'package:flutter_starter_kit/app/router/nav_tabs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('default landing route follows the first configured tab', () {
    expect(defaultLandingRoute, navTabs.first.path);
  });
}
