import 'dart:io';

import 'package:feedbackly/core/errors/failures.dart';
import 'package:feedbackly/core/services/media_service.dart';
import 'package:feedbackly/models/media_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempSourceDir;
  late Directory tempStorageDir;
  late LocalMediaService service;

  setUp(() async {
    tempSourceDir = await Directory.systemTemp.createTemp('fb_media_src_');
    tempStorageDir = await Directory.systemTemp.createTemp('fb_media_dst_');
    service = LocalMediaService(
      baseDirectoryProvider: () async => tempStorageDir,
    );
  });

  tearDown(() async {
    if (await tempSourceDir.exists()) {
      await tempSourceDir.delete(recursive: true);
    }
    if (await tempStorageDir.exists()) {
      await tempStorageDir.delete(recursive: true);
    }
  });

  test('persists valid image into app media directory and deletes safely', () async {
    final src = File('${tempSourceDir.path}/screenshot.png');
    await src.writeAsBytes(List<int>.filled(256, 7));

    final stored = await service.persistPickedFile(
      src.path,
      mediaType: MediaType.image,
    );

    expect(stored.fileName, 'screenshot.png');
    expect(stored.mediaType, MediaType.image);
    expect(stored.fileSize, 256);
    expect(await File(stored.filePath).exists(), isTrue);

    await service.deleteStoredFile(stored.filePath);
    expect(await File(stored.filePath).exists(), isFalse);
  });

  test('rejects unsupported file extensions and empty files', () async {
    final invalid = File('${tempSourceDir.path}/script.exe');
    await invalid.writeAsBytes([1, 2, 3]);

    expect(
      () => service.persistPickedFile(invalid.path, mediaType: MediaType.image),
      throwsA(isA<MediaFailure>()),
    );

    final emptyImg = File('${tempSourceDir.path}/empty.png');
    await emptyImg.writeAsBytes([]);

    expect(
      () => service.persistPickedFile(emptyImg.path, mediaType: MediaType.image),
      throwsA(isA<MediaFailure>()),
    );
  });
}
