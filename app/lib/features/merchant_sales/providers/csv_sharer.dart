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

/// Writes the file to the temp directory and opens the system share sheet, so
/// no storage permission is needed.
class SystemCsvSharer implements CsvSharer {
  const SystemCsvSharer();

  @override
  Future<void> share(SalesExport file) async {
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}${Platform.pathSeparator}${file.filename}';
    await File(path).writeAsBytes(file.bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(path, mimeType: 'text/csv')]),
    );
  }
}
