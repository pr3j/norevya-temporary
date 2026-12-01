import 'dart:async';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:norevya/core/result/result.dart';
import 'package:norevya/domain/repositories/export_import_repository.dart';
import 'package:norevya/providers/repository_providers.dart';

part 'export_import_controller.g.dart';

@riverpod
class ExportImportController extends _$ExportImportController {
  @override
  FutureOr<void> build() {}

  /// Writes the export to a temp file and returns its path, for the
  /// caller to hand to the OS share sheet.
  Future<String?> exportAndGetPath() async {
    state = const AsyncLoading();
    final result = await ref.read(exportImportRepositoryProvider).exportToJson();
    if (result.isFailure) {
      state = AsyncError((result as ResultError<String>).failure, StackTrace.current);
      return null;
    }
    final json = (result as Success<String>).value;
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/norevya_export_${DateTime.now().millisecondsSinceEpoch}.json');
    await file.writeAsString(json);
    state = const AsyncData(null);
    return file.path;
  }

  Future<ImportSummary?> importJson(String content) async {
    state = const AsyncLoading();
    final result = await ref.read(exportImportRepositoryProvider).importFromJson(content);
    return result.when(
      success: (summary) {
        state = const AsyncData(null);
        return summary;
      },
      failure: (f) {
        state = AsyncError(f, StackTrace.current);
        return null;
      },
    );
  }

  Future<bool> clearAllData() async {
    state = const AsyncLoading();
    final result = await ref.read(exportImportRepositoryProvider).clearAllData();
    return result.when(
      success: (_) {
        state = const AsyncData(null);
        return true;
      },
      failure: (f) {
        state = AsyncError(f, StackTrace.current);
        return false;
      },
    );
  }
}
