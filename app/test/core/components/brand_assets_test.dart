import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Tests run with cwd app/; the brand sources live in ../brand/svg.
const _brands = ['studyfuel', 'partnerfuel', 'adminfuel'];

String _read(String path) => File(path).readAsStringSync();

void main() {
  test('marks share one viewBox, carry no label, and the app copies match the sources', () {
    final boxes = <String>{};
    for (final b in _brands) {
      final svg = _read('../brand/svg/$b-mark.svg');
      expect(svg, isNot(contains('<text')), reason: b);
      boxes.add(RegExp(r'viewBox="[^"]*"').firstMatch(svg)!.group(0)!);
    }
    expect(boxes, hasLength(1));
    for (final b in ['studyfuel', 'partnerfuel']) {
      expect(_read('assets/brand/$b-mark.svg'), _read('../brand/svg/$b-mark.svg'), reason: b);
    }
  });

  test('every wordmark line reuses StudyFuel\'s ribbon paths', () {
    Set<String> ribbons(String b) => RegExp(r'<path[^>]*fill="url\(#[^>]*>')
        .allMatches(_read('../brand/svg/$b-wordmark-line.svg'))
        .map((m) => RegExp(r'\sd="([^"]*)"').firstMatch(m.group(0)!)!.group(1)!)
        .toSet();
    final reference = ribbons('studyfuel');
    expect(reference, isNotEmpty);
    expect(ribbons('partnerfuel'), reference);
    expect(ribbons('adminfuel'), reference);
  });

  test('every on-dark asset has a base file', () {
    final dark = Directory('assets/brand').listSync().map((e) => e.path).where((p) => p.endsWith('-on-dark.svg'));
    expect(dark, isNotEmpty);
    for (final p in dark) {
      expect(File(p.replaceFirst('-on-dark', '')).existsSync(), isTrue, reason: p);
    }
  });
}
