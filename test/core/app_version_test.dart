import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:squig/core/constants.dart';

void main() {
  test('drawer version matches pubspec version', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(r'^version:\s*([^+\s]+)', multiLine: true)
        .firstMatch(pubspec)!
        .group(1);
    expect(AppConstants.appVersion, version);
  });
}
