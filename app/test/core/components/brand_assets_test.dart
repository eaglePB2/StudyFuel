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

  test('every wordmark line carries its own mark\'s ribbon, right as in the mark and left mirrored', () {
    // Same drawing = same sequence of path commands; the coordinates differ (scaled, placed, mirrored).
    String shape(String d) => d.replaceAll(RegExp(r'[^MLCHVZ]'), '');
    final d = RegExp(r'\sd="([^"]*)"');
    for (final b in _brands) {
      final mark = RegExp(r'<path[^>]*>').allMatches(_read('../brand/svg/$b-mark.svg')).map((m) => shape(d.firstMatch(m.group(0)!)!.group(1)!)).toList();
      final line = RegExp(r'<path class="ribbon"[^>]*>').allMatches(_read('../brand/svg/$b-wordmark-line.svg')).map((m) => shape(d.firstMatch(m.group(0)!)!.group(1)!)).toList();
      final ribbon = mark.sublist(mark.length - 2);
      expect(line, hasLength(4), reason: b);
      expect(line.sublist(0, 2), ribbon, reason: '$b left');
      expect(line.sublist(2), ribbon, reason: '$b right');
    }
  });

  test('every on-dark asset has a base file', () {
    final dark = Directory('assets/brand').listSync().map((e) => e.path).where((p) => p.endsWith('-on-dark.svg'));
    expect(dark, isNotEmpty);
    for (final p in dark) {
      expect(File(p.replaceFirst('-on-dark', '')).existsSync(), isTrue, reason: p);
    }
  });
}
