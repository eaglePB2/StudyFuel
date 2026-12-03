import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:studyfuel/features/merchant_sales/data/partner_sales_repository.dart';
import 'package:studyfuel/features/merchant_sales/providers/csv_sharer.dart';

void main() {
  late Directory temp;
  late Directory exports;
  late File other;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('csv_sharer_test');
    exports = Directory('${temp.path}/${SystemCsvSharer.folderName}')
      ..createSync();
    File('${exports.path}/old-export.csv').writeAsStringSync('names');
    other = File('${temp.path}/unrelated.txt')..writeAsStringSync('keep');
  });
  tearDown(() => temp.deleteSync(recursive: true));

  final export = SalesExport('new.csv', Uint8List.fromList([0x61]));

  SystemCsvSharer sharer(Future<void> Function(String path) open) =>
      SystemCsvSharer(tempDir: () async => temp, openShareSheet: open);

  test('sweeps leftovers, keeps other files, deletes after share', () async {
    String? seen;
    await sharer((path) async {
      seen = path;
      expect(File(path).existsSync(), isTrue);
      expect(File('${exports.path}/old-export.csv').existsSync(), isFalse);
    }).share(export);
    expect(seen, endsWith('new.csv'));
    expect(File(seen!).existsSync(), isFalse);
    expect(other.existsSync(), isTrue);
  });

  test('deletes the file when the share sheet throws', () async {
    late String seen;
    await expectLater(
      sharer((path) async {
        seen = path;
        throw StateError('no share');
      }).share(export),
      throwsStateError,
    );
    expect(File(seen).existsSync(), isFalse);
    expect(other.existsSync(), isTrue);
  });
}
