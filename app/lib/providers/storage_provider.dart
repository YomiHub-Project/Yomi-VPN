import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Yomi-VPN: app data folder (Android: app documents; Windows:
/// Documents\Yomi-VPN).
class StorageProvider {
  Future<Directory?> getDefaultDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Platform.isAndroid
        ? docs
        : Directory(p.join(docs.path, 'Yomi-VPN'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }
}
