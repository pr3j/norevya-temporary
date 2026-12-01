import 'package:flutter/services.dart' show rootBundle;
import 'package:norevya/core/result/result.dart';
import 'package:norevya/domain/repositories/export_import_repository.dart';

/// Reuses the same tested import path as Settings > Import data — sample
/// data is just an ordinary export file bundled as an asset. Always
/// additive, same as any import: seeding twice creates duplicates rather
/// than silently doing nothing or overwriting.
class SampleDataService {
  SampleDataService(this._exportImportRepository);
  final ExportImportRepository _exportImportRepository;

  Future<Result<ImportSummary>> seed() async {
    final jsonString = await rootBundle.loadString('assets/sample_data/sample_library.json');
    return _exportImportRepository.importFromJson(jsonString);
  }
}
