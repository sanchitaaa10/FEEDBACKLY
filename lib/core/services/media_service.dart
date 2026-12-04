import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

import '../../models/media_model.dart';
import '../constants/app_constants.dart';
import '../errors/failures.dart';
import '../utils/app_logger.dart';
import '../utils/formatters.dart';

/// Handles picking, validating, persisting, and cleaning up feedback media files.
abstract class MediaService {
  Future<MediaModel?> pickImage({required ImageSource source});
  Future<MediaModel?> pickVideo({required ImageSource source});
  Future<MediaModel?> pickMediaDocument();
  Future<MediaModel> persistPickedFile(
    String sourcePath, {
    required MediaType mediaType,
  });
  Future<void> deleteStoredFile(String filePath);
}

class LocalMediaService implements MediaService {
  LocalMediaService({
    ImagePicker? imagePicker,
    this._documentPathPicker,
    Uuid? uuid,
    Future<Directory> Function()? baseDirectoryProvider,
  })  : _imagePicker = imagePicker ?? ImagePicker(),
        _uuid = uuid ?? const Uuid(),
        _baseDirectoryProvider =
            baseDirectoryProvider ?? getApplicationDocumentsDirectory;

  final ImagePicker _imagePicker;
  final Future<String?> Function()? _documentPathPicker;
  final Uuid _uuid;
  final Future<Directory> Function() _baseDirectoryProvider;

  Future<Directory> _ensureMediaDirectory() async {
    final baseDir = await _baseDirectoryProvider();
    final mediaDir = Directory(p.join(baseDir.path, AppConstants.mediaDirectoryName));
    if (!await mediaDir.exists()) {
      await mediaDir.create(recursive: true);
    }
    return mediaDir;
  }

  Future<void> _ensurePermissionForSource(ImageSource source) async {
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (status.isPermanentlyDenied) {
        throw const MediaFailure(
          'Camera access is permanently denied. Enable it in system settings.',
          code: 'permission-denied',
        );
      }
      if (status.isDenied) {
        throw const MediaFailure(
          'Camera permission is required to capture photos or videos.',
          code: 'permission-denied',
        );
      }
    }
  }

  @override
  Future<MediaModel?> pickImage({required ImageSource source}) async {
    await _ensurePermissionForSource(source);
    final XFile? picked = await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 2048,
      maxHeight: 2048,
    );
    if (picked == null) return null;
    return persistPickedFile(picked.path, mediaType: MediaType.image);
  }

  @override
  Future<MediaModel?> pickVideo({required ImageSource source}) async {
    await _ensurePermissionForSource(source);
    final XFile? picked = await _imagePicker.pickVideo(
      source: source,
      maxDuration: const Duration(minutes: 3),
    );
    if (picked == null) return null;
    return persistPickedFile(picked.path, mediaType: MediaType.video);
  }

  @override
  Future<MediaModel?> pickMediaDocument() async {
    final String? path;
    if (_documentPathPicker != null) {
      path = await _documentPathPicker();
    } else {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const [
          'png',
          'jpg',
          'jpeg',
          'webp',
          'mp4',
          'mov',
          'm4v',
        ],
      );
      path = files.isEmpty ? null : files.first.path;
    }
    if (path == null) return null;

    final ext = p.extension(path).toLowerCase();
    final type = AppConstants.allowedVideoExtensions.contains(ext)
        ? MediaType.video
        : MediaType.image;
    return persistPickedFile(path, mediaType: type);
  }

  @override
  Future<MediaModel> persistPickedFile(
    String sourcePath, {
    required MediaType mediaType,
  }) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw const MediaFailure('Selected media file could not be found.');
    }

    final ext = p.extension(sourcePath).toLowerCase();
    final allowed = mediaType == MediaType.image
        ? AppConstants.allowedImageExtensions
        : AppConstants.allowedVideoExtensions;

    if (!allowed.contains(ext)) {
      throw MediaFailure(
        'Unsupported ${mediaType.value} format ($ext). Allowed: ${allowed.join(', ')}',
      );
    }

    final fileSize = await sourceFile.length();
    if (fileSize <= 0) {
      throw const MediaFailure('Selected media file is empty.');
    }

    final maxBytes = mediaType == MediaType.image
        ? AppConstants.maxImageSizeBytes
        : AppConstants.maxVideoSizeBytes;

    if (fileSize > maxBytes) {
      throw MediaFailure(
        'File exceeds the ${Formatters.formatFileSize(maxBytes)} limit '
        '(${Formatters.formatFileSize(fileSize)}).',
      );
    }

    final mediaDir = await _ensureMediaDirectory();
    final originalName = p.basename(sourcePath).replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final uniqueName = '${_uuid.v4().substring(0, 8)}_$originalName';
    final destinationPath = p.join(mediaDir.path, uniqueName);

    final copiedFile = await sourceFile.copy(destinationPath);
    AppLogger.info('MediaService', 'Stored ${mediaType.value} ($fileSize bytes)');

    return MediaModel(
      fileName: originalName,
      filePath: copiedFile.path,
      mediaType: mediaType,
      fileSize: fileSize,
      createdAt: DateTime.now().toUtc(),
    );
  }

  @override
  Future<void> deleteStoredFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      AppLogger.error('MediaService', 'Failed deleting file', e);
    }
  }
}
