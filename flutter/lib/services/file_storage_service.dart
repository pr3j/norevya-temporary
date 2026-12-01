import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Copies user-picked images into app-private storage so we never depend
/// on a picker-provided temp path surviving past this session.
class FileStorageService {
  Future<String> saveCoverImage(File source) async {
    final appDir = await getApplicationDocumentsDirectory();
    final coversDir = Directory(p.join(appDir.path, 'covers'));
    if (!await coversDir.exists()) {
      await coversDir.create(recursive: true);
    }
    final extension = p.extension(source.path);
    final fileName = '${const Uuid().v4()}$extension';
    final destination = p.join(coversDir.path, fileName);
    await source.copy(destination);
    return destination;
  }
}
