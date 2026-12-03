import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:studyfuel/features/merchant_sales/data/partner_sales_repository.dart';

/// Hands a downloaded CSV to the user. A seam for tests: the real one needs
/// platform channels.
// ignore: one_member_abstracts
abstract interface class CsvSharer {
  Future<void> share(SalesExport file);
}

final csvSharerProvider = Provider<CsvSharer>((ref) => const SystemCsvSharer());

Future<void> _openShareSheet(String path) => SharePlus.instance.share(
  ShareParams(files: [XFile(path, mimeType: 'text/csv')]),
);

/// Writes the file to its own folder in the temp directory and opens the
/// system share sheet, so no storage permission is needed. The export holds
/// customer names, so it is deleted once the sheet returns (or fails), and
/// leftovers from a killed run are swept before the next export.
class SystemCsvSharer implements CsvSharer {
  const SystemCsvSharer({
    this.tempDir = getTemporaryDirectory,
    this.openShareSheet = _openShareSheet,
  });

  /// Only this folder is ever cleared.
  static const folderName = 'studyfuel-sales-exports';

  final Future<Directory> Function() tempDir;
  final Future<void> Function(String path) openShareSheet;

  @override
  Future<void> share(SalesExport file) async {
    final root = await tempDir();
    final dir = Directory('${root.path}${Platform.pathSeparator}$folderName');
    if (dir.existsSync()) await dir.delete(recursive: true);
    await dir.create(recursive: true);
    final out = File('${dir.path}${Platform.pathSeparator}${file.filename}');
    try {
      await out.writeAsBytes(file.bytes, flush: true);
      await openShareSheet(out.path);
    } finally {
      if (out.existsSync()) await out.delete();
    }
  }
}
