import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:prifono_caa/app/app_version.dart';

void main() {
  test('appVersionName e appBuildNumber seguem o pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(
      r'^version:\s*(\S+)\+(\d+)\s*$',
      multiLine: true,
    ).firstMatch(pubspec);
    expect(match, isNotNull, reason: 'version: nome+build não achada');
    expect(appVersionName, match!.group(1));
    expect(appBuildNumber, int.parse(match.group(2)!));
  });
}
